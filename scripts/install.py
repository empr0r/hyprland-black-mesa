#!/usr/bin/env python3
"""Install the selected dotfiles; never reload the desktop or enable services."""
import argparse
from datetime import datetime
import hashlib
import json
import os
from pathlib import Path
import pwd
import shutil
import stat
import subprocess
import sys
import tempfile
import uuid

REPO = Path(__file__).resolve().parents[1]
TREES = {
    'hypr': ['hypr'], 'waybar': ['waybar'], 'wofi': ['wofi'],
    'kitty': ['kitty'], 'fastfetch': ['fastfetch'], 'gtk': ['gtk-3.0'],
    'thunar': ['Thunar', 'xfce4'], 'portals': ['xdg-desktop-portal'],
}
COMPONENTS = [*TREES, 'shell', 'electron']


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_target(path):
    """Refuse symlink traversal and file/directory collisions before any writes."""
    for parent in path.parents:
        if parent.is_symlink() or (parent.exists() and not parent.is_dir()):
            raise ValueError(f'Unsafe/non-directory parent: {parent}')
    if path.is_symlink() or (path.exists() and not path.is_file()):
        raise ValueError(f'Target is a symlink or not a regular file: {path}')


def user_plan(repo, home, components):
    plan = []
    for component in components:
        for tree in TREES.get(component, []):
            source = repo / tree
            if not source.is_dir():
                raise ValueError(f'Missing component: {source}')
            for item in sorted(source.rglob('*')):
                if item.is_symlink():
                    raise ValueError(f'Source symlinks are not supported: {item}')
                if item.is_file():
                    plan.append((item, home / '.config' / tree / item.relative_to(source)))
        if component == 'shell':
            plan.extend((repo / name, home / name) for name in ('.bashrc', '.bashrc_help'))
        if component == 'electron':
            plan.append((repo / 'electron-flags.conf', home / '.config/electron-flags.conf'))
    return plan


def system_plan(repo, root=Path('/')):
    return [(repo / 'greetd' / name, root / 'etc/greetd' / name)
            for name in ('config.toml', 'regreet.toml', 'regreet.css')] + [
        (repo / 'backgrounds/blackmesa.png', root / 'usr/share/backgrounds/blackmesa.png')]


def validate_plan(plan, root):
    for source, target in plan:
        if source.is_symlink() or not source.is_file():
            raise ValueError(f'Missing/unsupported source: {source}')
        if not target.is_relative_to(root):
            raise ValueError(f'Target outside destination: {target}')
        check_target(target)


def atomic_copy(source, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix='.black-mesa-', dir=target.parent)
    os.close(fd)
    try:
        shutil.copy2(source, temporary)
        os.replace(temporary, target)
    finally:
        if os.path.lexists(temporary):
            os.unlink(temporary)


def install_files(plan, root, backup_base, dry_run=False, kind='user'):
    validate_plan(plan, root)
    for source, target in plan:
        print(f'{"Would install" if dry_run else "Install"}: {target}')
    if dry_run or not plan:
        return None
    check_target(backup_base / 'placeholder')
    backup = backup_base / (datetime.now().strftime('%Y%m%d-%H%M%S') + '-' + uuid.uuid4().hex[:8])
    backup.mkdir(parents=True, mode=0o700)
    records = []
    # Back up everything before replacing the first destination file.
    for source, target in plan:
        relative = target.relative_to(root)
        saved = backup / 'files' / relative
        existed = target.exists()
        if existed:
            saved.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(target, saved)
        records.append({'target': str(relative), 'existed': existed, 'installed_sha256': digest(source)})
    manifest = {'version': 1, 'kind': kind, 'root': str(root), 'files': records}
    (backup / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    applied = []
    try:
        for (source, target), record in zip(plan, records):
            atomic_copy(source, target)
            applied.append(record)
    except BaseException:
        for record in reversed(applied):
            target = root / record['target']
            if record['existed']:
                atomic_copy(backup / 'files' / record['target'], target)
            else:
                target.unlink(missing_ok=True)
        print(f'Install failed; changed files rolled back. Backup: {backup}', file=sys.stderr)
        raise
    print(f'Backup: {backup}')
    return backup


def restore_backup(backup, dry_run=False):
    manifest = json.loads((backup / 'manifest.json').read_text())
    if manifest.get('version') != 1 or manifest.get('kind') not in ('user', 'system'):
        raise ValueError('Unsupported backup manifest')
    if manifest['kind'] == 'user' and os.geteuid() == 0:
        raise ValueError('Restore user backups as your normal user to preserve file ownership')
    if manifest['kind'] == 'system' and os.geteuid() != 0 and not dry_run:
        raise ValueError('System backup restoration requires sudo')
    root = Path(manifest['root'])
    if not root.is_absolute():
        raise ValueError('Invalid backup root')
    for record in manifest['files']:
        relative = Path(record['target'])
        if relative.is_absolute() or '..' in relative.parts:
            raise ValueError('Invalid path in backup manifest')
        target = root / relative
        check_target(target)
        if target.exists() and digest(target) != record['installed_sha256']:
            raise ValueError(f'Changed since installation; preserve/reconcile this file before restoring: {target}')
        if record['existed']:
            saved = backup / 'files' / relative
            check_target(saved)
            if not saved.is_file():
                raise ValueError(f'Missing backup file: {saved}')
    for record in reversed(manifest['files']):
        target = root / record['target']
        print(f'{"Would restore" if dry_run else "Restore"}: {target}')
        if dry_run:
            continue
        if record['existed']:
            atomic_copy(backup / 'files' / record['target'], target)
        else:
            target.unlink(missing_ok=True)
    if not dry_run:
        print('Restored files. Empty directories are retained. Installed packages are unchanged.')


def parse_components(value):
    names = [name.strip() for name in value.split(',') if name.strip()]
    unknown = set(names) - set(COMPONENTS)
    if unknown:
        raise ValueError('Unknown components: ' + ', '.join(sorted(unknown)))
    return list(dict.fromkeys(names))


def package_command(components, greetd):
    packages = json.loads((REPO / 'packages/arch.json').read_text())
    selected = components + (['greetd'] if greetd else [])
    return ['sudo', 'pacman', '-S', '--needed', *sorted({p for c in selected for p in packages[c]})]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--dry-run', action='store_true', help='Print the plan; write nothing and execute no package/system commands')
    parser.add_argument('--only', default=','.join(COMPONENTS), metavar='COMPONENTS', help='Comma-separated components (default: all user components)')
    parser.add_argument('--skip', default='', metavar='COMPONENTS', help='Exclude selected components')
    parser.add_argument('--list', action='store_true', help='List available components')
    parser.add_argument('--home', type=Path, default=Path.home(), help='Destination home directory (also useful for staging)')
    parser.add_argument('--packages', action='store_true', help='Install selected Arch dependencies using pacman; retains pacman confirmation')
    parser.add_argument('--greetd', action='store_true', help='Also install system greeter files using sudo; does not enable/restart greetd')
    parser.add_argument('--restore', type=Path, metavar='BACKUP', help='Restore a backup if its installed files have not subsequently changed')
    parser.add_argument('--system-only', action='store_true', help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    if args.list:
        print('\n'.join(COMPONENTS)); return 0
    if args.restore:
        restore_backup(args.restore.expanduser().resolve(), args.dry_run); return 0
    if args.system_only:
        if os.geteuid() != 0:
            raise ValueError('The system greeter step requires root')
        pwd.getpwnam('greeter')
        for executable in ('greetd', 'cage', 'regreet'):
            if not shutil.which(executable):
                raise ValueError(f'Missing greeter executable: {executable}')
        install_files(system_plan(REPO), Path('/'), Path('/var/lib/black-mesa/backups'), args.dry_run, 'system')
        print('Greeter files installed. No display-manager service was enabled, stopped or restarted.')
        return 0
    if os.geteuid() == 0:
        raise ValueError('Run install.sh as your normal user; --greetd uses sudo only for its system step')
    home = args.home.expanduser().absolute()
    if not home.is_dir() or home.is_symlink():
        raise ValueError('--home must be an existing real directory')
    components = [c for c in parse_components(args.only) if c not in parse_components(args.skip)]
    if not components and not args.greetd:
        raise ValueError('No components selected')
    plan = user_plan(REPO, home, components)
    validate_plan(plan, home)
    if args.packages:
        cmd = package_command(components, args.greetd)
        if args.dry_run:
            print('Would run:', ' '.join(cmd))
        else:
            if not shutil.which('pacman'):
                raise ValueError('--packages supports Arch Linux; install dependencies manually on other distributions')
            subprocess.run(cmd, check=True)
    backup = install_files(plan, home, home / '.local/state/black-mesa-installer', args.dry_run)
    if args.greetd:
        if args.dry_run:
            for _, target in system_plan(REPO): print('Would install with sudo:', target)
        else:
            subprocess.run(['sudo', '--', sys.executable, str(Path(__file__).resolve()), '--system-only'], check=True)
    if not args.dry_run:
        print('Finished. No applications or services were restarted.')
        if 'shell' in components: print('New terminals load the Bash config; existing terminals: source ~/.bashrc')
        if 'hypr' in components: print('Log into Hyprland to start the desktop components. See README.md for reload instructions.')
        if backup: print(f'Restore with: ./install.sh --restore "{backup}"')
    return 0


if __name__ == '__main__':
    try:
        raise SystemExit(main())
    except (ValueError, OSError, KeyError, subprocess.CalledProcessError) as error:
        print(f'Error: {error}', file=sys.stderr)
        raise SystemExit(1)
