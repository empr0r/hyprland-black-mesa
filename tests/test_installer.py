import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

sys.dont_write_bytecode = True
REPO = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('installer', REPO / 'scripts/install.py')
installer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(installer)


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='black-mesa-test-')
        self.addCleanup(self.tmp.cleanup)
        self.home = Path(self.tmp.name) / 'home with spaces'
        self.home.mkdir()
        self.backups = self.home / '.local/state/black-mesa-installer'
        self.output = io.StringIO()
        self.enterContext(contextlib.redirect_stdout(self.output))

    def install(self, components):
        return installer.install_files(installer.user_plan(REPO, self.home, components), self.home, self.backups)

    def snapshot(self):
        return {str(p.relative_to(self.home)): (p.read_bytes(), stat.S_IMODE(p.stat().st_mode))
                for p in self.home.rglob('*') if p.is_file()}

    def test_all_components_and_permissions(self):
        backup = self.install(installer.COMPONENTS)
        plan = installer.user_plan(REPO, self.home, installer.COMPONENTS)
        for source, target in plan:
            self.assertEqual(source.read_bytes(), target.read_bytes())
        self.assertTrue(os.access(self.home / '.config/hypr/scripts/autostart.sh', os.X_OK))
        self.assertTrue(os.access(self.home / '.config/waybar/scripts/net_status.sh', os.X_OK))
        self.assertTrue((backup / 'manifest.json').is_file())
        self.assertFalse((self.home / '.config/hypr/hyprland.conf').exists())
        self.assertFalse((self.home / '.config/gtk-3.0/bookmarks').exists())
        self.assertEqual((REPO / 'waybar/config.jsonc').read_bytes(), (self.home / '.config/waybar/config.jsonc').read_bytes())

    def test_dry_run_is_read_only_including_packages_and_greeter(self):
        before = self.snapshot()
        with mock.patch.object(installer.os, 'geteuid', return_value=1000), mock.patch.object(installer.subprocess, 'run') as run:
            installer.main(['--home', str(self.home), '--dry-run', '--packages', '--greetd'])
            run.assert_not_called()
        self.assertEqual(before, self.snapshot())
        self.assertEqual(list(self.home.iterdir()), [])

    def test_selection_and_skip(self):
        with mock.patch.object(installer.os, 'geteuid', return_value=1000):
            installer.main(['--home', str(self.home), '--only', 'kitty,gtk,shell', '--skip', 'gtk,shell'])
        self.assertTrue((self.home / '.config/kitty/kitty.conf').exists())
        self.assertFalse((self.home / '.config/gtk-3.0').exists())
        self.assertFalse((self.home / '.bashrc').exists())

    def test_unknown_component_rejected_before_writing(self):
        with self.assertRaises(ValueError), mock.patch.object(installer.os, 'geteuid', return_value=1000):
            installer.main(['--home', str(self.home), '--only', 'kittty'])
        self.assertEqual(list(self.home.iterdir()), [])

    def test_backups_and_unrelated_files(self):
        target = self.home / '.config/kitty/kitty.conf'; target.parent.mkdir(parents=True)
        target.write_text('original\n'); target.chmod(0o600)
        unrelated = target.parent / 'local-extra.conf'; unrelated.write_text('keep\n')
        backup = self.install(['kitty'])
        saved = backup / 'files/.config/kitty/kitty.conf'
        self.assertEqual(saved.read_text(), 'original\n')
        self.assertEqual(stat.S_IMODE(saved.stat().st_mode), 0o600)
        self.assertEqual(unrelated.read_text(), 'keep\n')

    def test_repeat_install_then_restore_both_generations(self):
        target = self.home / '.bashrc'; target.write_text('original shell\n')
        first = self.install(['shell'])
        second = self.install(['shell'])
        self.assertNotEqual(first, second)
        installer.restore_backup(second)
        self.assertEqual(target.read_bytes(), (REPO / '.bashrc').read_bytes())
        installer.restore_backup(first)
        self.assertEqual(target.read_text(), 'original shell\n')
        self.assertFalse((self.home / '.bashrc_help').exists())

    def test_restore_refuses_post_install_edits(self):
        backup = self.install(['shell'])
        (self.home / '.bashrc').write_text('my later edits\n')
        before = self.snapshot()
        with self.assertRaises(ValueError): installer.restore_backup(backup)
        self.assertEqual(before, self.snapshot())

    def test_user_restore_rejects_root(self):
        backup = self.install(['shell'])
        with mock.patch.object(installer.os, 'geteuid', return_value=0), self.assertRaises(ValueError):
            installer.restore_backup(backup)

    def test_restore_preview_is_read_only(self):
        backup = self.install(['shell'])
        before = self.snapshot()
        installer.restore_backup(backup, dry_run=True)
        self.assertEqual(before, self.snapshot())

    def test_restore_rejects_manifest_path_escape(self):
        backup = self.install(['shell'])
        path = backup / 'manifest.json'
        data = json.loads(path.read_text()); data['files'][0]['target'] = '../outside'
        path.write_text(json.dumps(data))
        with self.assertRaises(ValueError): installer.restore_backup(backup)

    def test_symlink_target_rejected(self):
        external = Path(self.tmp.name) / 'external'; external.write_text('do not touch')
        (self.home / '.bashrc').symlink_to(external)
        with self.assertRaises(ValueError): self.install(['shell'])
        self.assertEqual(external.read_text(), 'do not touch')
        self.assertTrue((self.home / '.bashrc').is_symlink())
        self.assertFalse(self.backups.exists())

    def test_symlink_parent_rejected(self):
        external = Path(self.tmp.name) / 'outside'; external.mkdir()
        (self.home / '.config').symlink_to(external, target_is_directory=True)
        with self.assertRaises(ValueError): self.install(['kitty'])
        self.assertEqual(list(external.iterdir()), [])

    def test_late_directory_conflict_causes_no_partial_install(self):
        (self.home / '.bashrc_help').mkdir()
        with self.assertRaises(ValueError): self.install(['shell'])
        self.assertFalse((self.home / '.bashrc').exists())
        self.assertFalse(self.backups.exists())

    def test_failure_rolls_back_replaced_and_new_files(self):
        source = Path(self.tmp.name) / 'sources'; source.mkdir()
        plan = []
        for name in ('one', 'two', 'three'):
            src = source / name; src.write_text('new ' + name)
            plan.append((src, self.home / name))
        (self.home / 'one').write_text('old one')
        original_copy = installer.atomic_copy
        count = 0
        def fail_third(src, target):
            nonlocal count
            count += 1
            if count == 3: raise OSError('simulated copy failure')
            original_copy(src, target)
        with mock.patch.object(installer, 'atomic_copy', side_effect=fail_third), self.assertRaises(OSError):
            installer.install_files(plan, self.home, self.backups)
        self.assertEqual((self.home / 'one').read_text(), 'old one')
        self.assertFalse((self.home / 'two').exists())
        self.assertFalse((self.home / 'three').exists())

    def test_greeter_plan_staged_without_privilege(self):
        root = Path(self.tmp.name) / 'system'; root.mkdir()
        backup = installer.install_files(installer.system_plan(REPO, root), root, root / 'var/lib/backups', kind='system')
        self.assertIn('user = "greeter"', (root / 'etc/greetd/config.toml').read_text())
        self.assertEqual((root / 'usr/share/backgrounds/blackmesa.png').read_bytes(), (REPO / 'backgrounds/blackmesa.png').read_bytes())
        self.assertEqual(json.loads((backup / 'manifest.json').read_text())['kind'], 'system')

    def test_package_list_is_deduplicated_and_not_unattended(self):
        cmd = installer.package_command(['hypr', 'waybar', 'wofi'], True)
        self.assertEqual(cmd[:4], ['sudo', 'pacman', '-S', '--needed'])
        self.assertEqual(len(cmd[4:]), len(set(cmd[4:])))
        self.assertIn('greetd-regreet', cmd)
        self.assertNotIn('--noconfirm', cmd)

    def test_shell_files_parse(self):
        files = [REPO / 'install.sh', REPO / '.bashrc', *sorted((REPO / 'hypr/scripts').glob('*.sh')), *sorted((REPO / 'waybar/scripts').glob('*.sh'))]
        for file in files:
            result = subprocess.run(['bash', '-n', str(file)], text=True, capture_output=True)
            self.assertEqual(result.returncode, 0, f'{file}: {result.stderr}')

    def test_shell_wrapper_from_other_working_directory(self):
        result = subprocess.run(['bash', str(REPO / 'install.sh'), '--list'], cwd=self.home, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.splitlines(), installer.COMPONENTS)


if __name__ == '__main__': unittest.main()
