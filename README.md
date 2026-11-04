<div align="center">

<img src="waybar/icons/blackmesa.svg" alt="Black Mesa insignia" width="88" />

# Black Mesa · Hyprland

**Fast. Functional. No Bullshit.**

HEV amber. Charcoal panels. Scanlines. A keyboard-first workstation built around muscle memory.

[![Hyprland](https://img.shields.io/badge/Hyprland-0.57%2B-fa9c1e?logo=hyprland&logoColor=white)](hypr/hyprland.lua)
[![Platform](https://img.shields.io/badge/Platform-Arch_Linux-1793D1?logo=archlinux&logoColor=white)](#installation)
[![Configuration](https://img.shields.io/badge/Configuration-Lua-ffcc66?logo=lua&logoColor=black)](hypr/hyprland.lua)
[![Installer](https://img.shields.io/badge/Installer-Python_3.10%2B-3776AB?logo=python&logoColor=white)](install.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[Quick start](#quick-start) · [Preview](#preview) · [Keybindings](#keybindings) · [Installation](#installation) · [ReGreet](#regreet) · [Restore](#installer-backups-and-restore)

</div>

A minimal, keyboard-first Hyprland setup built for speed, clarity, and control.

This is not a showcase rice.  
This is a workstation that prioritizes **visibility, intent, and muscle memory** over softness or novelty.

Everything here exists because it serves a purpose. Nothing is themed “just because.”

Inspired by **Half-Life** and **Black Mesa** - industrial, utilitarian, and hostile to ambiguity.

## Preview

<details open>
<summary><strong>Desktop overview</strong></summary>

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/183aee99-5d09-40e5-ac4a-e8e9249ed6c8" />

</details>
<details open>
<summary><strong>Desktop and instrument panel</strong></summary>

<img width="1920" height="1023" alt="image" src="https://github.com/user-attachments/assets/6c2564e7-648d-4eb5-9769-464565c295b8" />

</details>
<details open>
<summary><strong>Application detail</strong></summary>

<img width="1009" height="550" alt="image" src="https://github.com/user-attachments/assets/d2924165-9698-41bc-b99c-fb5b48dc6cff" />

</details>


---
## Quick start

Requires an up-to-date Arch system, **Bash**, **Python 3.10+**, and **Hyprland 0.57+** (installed through the package option if needed).

```bash
sudo pacman -S --needed git python
git clone https://github.com/empr0r/hyprland-black-mesa.git
cd hyprland-black-mesa
./install.sh --dry-run --packages --greetd
./install.sh --packages --greetd
```

The first invocation previews the complete plan. The second installs all exported user components, their Arch dependencies, and the system greeter files. Pacman retains its normal confirmation prompt. See [ReGreet](#regreet) to arrange login-service activation.

> **What gets replaced?** All user components are selected by default, including `.bashrc`, GTK styling, and Thunar preferences. Existing files are backed up first. Use `--skip gtk,thunar,shell` to keep those components or `--only hypr,waybar,wofi,kitty` for a smaller selection.

[Full installation guide](#installation) · [Component list](#installer-component-names) · [Backups and restoration](#installer-backups-and-restore)

---

## Table of Contents

- [Quick start](#quick-start)
- [Preview](#preview)
- [Components](#components)
- [Keybindings](#keybindings)
  - [Launch / Session](#launch--session)
  - [Focus Movement](#focus-movement)
  - [Window Movement](#window-movement)
  - [Layout](#layout)
  - [Workspaces](#workspaces)
  - [Screenshots](#screenshots)
  - [Audio (PipeWire)](#audio-pipewire)
  - [Mouse (Optional)](#mouse-optional)
- [Installation](#installation)
- [ReGreet](#regreet)
- [.bashrc](#bashrc)
- [Installer backups and restore](#installer-backups-and-restore)
- [Activate the configuration](#activate-the-configuration)
- [Configuration and portability](#configuration-and-portability)
- [Verify the installer](#verify-the-installer)
- [License](#license)

## Components

- **Hyprland** - compositor and window management
- **Waybar** - instrument panel, not a toy clock
- **Wofi** - launcher, direct and obvious
- **Kitty** - fast, readable terminal
- **Mako** - notifications without drama
- **GTK 3** - globally themed, including Thunar. Yes you will use Thunar and you will like it. Dolphin is bloat
- **ReGreet (greetd)** - mandatory login flow

Only user-facing, moddable components are tracked.

### Installer component names

| Name | Installed files |
| --- | --- |
| `hypr` | Lua config, startup/screenshot helpers, desktop wallpaper |
| `waybar` | Bar config, stylesheet, SVG icons, network/volume/battery scripts |
| `wofi` | Application launcher stylesheet |
| `kitty` | Terminal palette |
| `fastfetch` | Logo and information layout |
| `gtk` | GTK 3 settings, Thunar stylesheet, scanline asset |
| `thunar` | Custom actions, accelerators, xfconf preferences |
| `portals` | Hyprland screen-sharing and GTK file-chooser preferences |
| `shell` | `.bashrc` and `.bashrc_help` (`hlp`) |
| `electron` | `~/.config/electron-flags.conf` for launchers that support this file |

Mako uses its default configuration. The battery module remains optional and commented out as in the desktop setup. Enabling it is a manual config choice; its script defaults to `BAT0` and accepts a `BATTERY` environment override.

### Why `xfce4/` is here

Thunar stores its preferences through **xfconf**, so its XML lives under `xfce4/xfconf/xfce-perchannel-xml/thunar.xml`. This carries the icon view, zoom levels, sorting, hidden-file setting, and saved layout. It is installed by the `thunar` component. The desktop session remains Hyprland.

### Why `xdg-desktop-portal/` is here

`portals.conf` chooses which service handles applications' portal requests. Screen sharing and screenshots use the Hyprland backend; file dialogs use GTK. Other requests try Hyprland, then GTK. It is installed by the `portals` component, with the corresponding packages available through `--packages`.

---

## Keybindings

### Launch / Session

| Keybind            | Action                     |
|--------------------|----------------------------|
| <kbd>Super</kbd> + Enter | Launch terminal (Kitty)    |
| <kbd>Super</kbd> + Space | App launcher (Wofi)        |
| <kbd>Super</kbd> + E | Open Thunar                |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + Q | Close active window        |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + R | Reload Hyprland config     |

---

### Focus Movement

*(IJKL, not arrows. This is intentional.)*

| Keybind      | Action         |
|--------------|----------------|
| <kbd>Super</kbd> + J | Focus left     |
| <kbd>Super</kbd> + L | Focus right    |
| <kbd>Super</kbd> + I | Focus up       |
| <kbd>Super</kbd> + K | Focus down     |

---

### Window Movement

| Keybind            | Action              |
|--------------------|---------------------|
| <kbd>Super</kbd> + <kbd>Shift</kbd> + J | Move window left    |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + L | Move window right   |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + I | Move window up      |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + K | Move window down    |

---

### Layout

| Keybind            | Action                     |
|--------------------|----------------------------|
| <kbd>Super</kbd> + F | Fullscreen (tiled)         |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + F | Toggle floating             |

Super + F preserves the old `fullscreen, 1` behavior: maximize while keeping gaps and the bar visible.

---

### Workspaces

| Keybind              | Action                      |
|----------------------|-----------------------------|
| <kbd>Super</kbd> + 1–9 | Switch to workspace 1–9     |
| <kbd>Super</kbd> + 0 | Switch to workspace 10      |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + 1–9 | Move window to workspace    |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + 0 | Move window to workspace 10 |

---

### Screenshots

| Keybind        | Action                    |
|----------------|---------------------------|
| Print | Fullscreen → Swappy       |
| <kbd>Shift</kbd> + Print | Selection → Swappy        |

---

### Audio (PipeWire)

| Keybind              | Action       |
|----------------------|--------------|
| XF86AudioRaiseVolume | Volume +5%   |
| XF86AudioLowerVolume | Volume −5%   |
| XF86AudioMute | Toggle mute  |
| XF86AudioMicMute | Toggle mic   |

---

### Mouse (Optional)

| Input               | Action        |
|---------------------|---------------|
| <kbd>Super</kbd> + Left Click | Move window   |
| <kbd>Super</kbd> + Right Click | Resize window |

---

## Installation

Requires **Hyprland 0.57+**, Bash, and Python 3.10+. Hyprland now reads `hypr/hyprland.lua`; older configs are archived under `legacy/`.

Clone the repo:

```sh
git clone https://github.com/empr0r/hyprland-black-mesa.git ~/dotfiles
cd ~/dotfiles
```
And throw the folders in the places they are supposed to go.

### Installer

Requires Bash and Python 3.10+. On Arch, install Python first if necessary:

```bash
sudo pacman -S --needed python
```

Run the installer from this repository as your normal user. Start with a preview:

```bash
./install.sh --dry-run
./install.sh
```

The default installs **all user components**, including `.bashrc`, GTK styling, and Thunar preferences. To keep your existing GTK/Thunar or shell configuration:

```bash
./install.sh --skip gtk,thunar,shell
```

Install only selected parts:

```bash
./install.sh --only hypr,waybar,wofi,kitty
./install.sh --list
```

To also install the selected components' Arch dependencies:

```bash
./install.sh --packages
```

Pacman keeps its normal confirmation prompts. The installer does not refresh package databases or perform a partial system upgrade. Use an up-to-date Arch system. On other distributions, install equivalent packages manually; the file installer itself does not require pacman.

`packages/arch.json` records the component dependencies. Hardware drivers, NetworkManager service setup, audio service setup, and optional shell-helper utilities remain system-administration choices. No services are enabled or restarted by the installer.

---

## ReGreet

ReGreet is **not optional**.

I refuse to use SDDM.

SDDM is bloated, fragile, hostile to customization, and miserable to work with.
Its theming system is opaque, its QML is a minefield, and every non-trivial change feels like fighting the tool instead of using it.

I don’t want to debug a display manager. I want it to **get out of the way**.

This setup uses **greetd + ReGreet** instead:

* Minimal
* Predictable
* Text-based configuration
* Easy to reason about
* Does exactly one job

Configs live in this repo under:

```
greetd/
├── config.toml
├── regreet.toml
└── regreet.css
```

They are installed directly to:

```
/etc/greetd/
```

The greeter installation step will fail if these files are missing.

You will use greetd.
You will not use SDDM.
You will like it.

### Installing the login configuration

Select the system greeter step explicitly:

```bash
./install.sh --packages --greetd
```

For only the greeter, without user configs:

```bash
./install.sh --only '' --packages --greetd
```

The portable configuration runs `cage -s -- regreet` as Arch's dedicated **greeter** account. It does not use the dotfile author's normal login account. The greetd package must provide this account; the installer checks for it and for `greetd`, `cage`, and `regreet` before copying system files.

The installer does **not** switch display managers or enable/start/restart greetd. After reviewing `/etc/greetd/config.toml`, arrange the display-manager switch yourself. If there is no competing display manager enabled, enable greetd for the next boot:

```bash
sudo systemctl enable greetd.service
```

The greeter wallpaper is included at `backgrounds/blackmesa.png`. Review the timezone in `greetd/regreet.toml` (currently `America/New_York`).

---

## `.bashrc`

Opinionated interactive shell config: sane defaults, useful aliases/functions, and a loud prompt.

### Included

- System defaults + completion (if present): `/etc/bashrc`, `bash-completion`
- History + terminal behavior tweaks
- Aliases for common commands + navigation
- Helper functions (files/dirs, search, networking, package helpers, crypto helpers)
- Custom prompt (date/time, cpu, jobs, git branch, cwd, dir stats, error decode)

### Docs
Full command/function documentation lives in **`.bashrc_help`**.  
Use: `hlp` (or `less .bashrc_help`).

### Notes

- Designed for interactive use. If you hate extra behavior, delete what you don’t want.
- Includes an optional `cd()` override that auto-runs `ls` after every `cd`. Comment it out if that’s not your thing.
- Some helpers assume common tools exist (e.g. `curl`, `tree`, `multitail`, `dmidecode`).

---

### Current shell behavior

`hlp` documents the aliases and helpers. `cpp FILE DIRECTORY` copies binary data with a progress bar and publishes only a completed copy. CPU activity is sampled between prompts; the first sample shows `--`. History is saved after every command and the prompt preserves the command's exit status.

`sfc` is an interactive maintenance command, not something the installer runs. It checks block-device and mount state before fsck, then checks packages and the existing AIDE baseline. It does not initialize or replace an AIDE baseline. Optional helpers such as `cipher`, package-manager wrappers, archive tools, and hardware reports may require additional utilities.

---

## Installer backups and restore

Existing files are backed up **before** replacement. Only files shipped by the selected components are installed; unrelated files in the destination directories are retained. Symlink targets/parents and file/directory collisions are rejected before installation.

User backups go to:

```text
~/.local/state/black-mesa-installer/TIMESTAMP-ID/
```

System greeter backups go to:

```text
/var/lib/black-mesa/backups/TIMESTAMP-ID/
```

Each backup has a `manifest.json` and a `files/` tree containing originals. An interrupted Python-level copy failure triggers rollback of that step's applied files. User and system installs are separate steps with separate backups; package operations are not rolled back. A power failure or forced process kill may require restoration from the manifest/backups.

Preview and restore using the actual path printed by the installer:

```bash
./install.sh --restore /path/to/backup --dry-run
./install.sh --restore /path/to/backup
```

For a system backup, use `sudo ./install.sh --restore /var/lib/black-mesa/backups/TIMESTAMP-ID`.

Restoration refuses to overwrite files edited since installation. Preserve/reconcile those edits first. Files newly introduced by the installer are removed; empty directories and installed packages remain.

`--dry-run` creates no backups, writes no files, and runs no package or system commands. `--home /path/to/existing/directory` supports staging/testing. Targets use the conventional `~/.config` layout; custom `XDG_CONFIG_HOME` layouts are not supported by these dotfiles.

## Activate the configuration

New terminals load the Bash config. For an existing Bash terminal:

```bash
source ~/.bashrc
```

Log into Hyprland to start Waybar, Mako, awww, and the polkit agent. For an already-running Hyprland 0.57+ session:

```bash
hyprctl reload
bash ~/.config/hypr/scripts/autostart.sh
hyprctl configerrors
```

Autostart avoids launching duplicate Waybar/Mako processes and waits for awww before setting the wallpaper. Already-running applications may need reopening to read their copied settings. Install Thunar preferences while Thunar and its xfconf session are stopped (for example, from another session); a running xfconf daemon can overwrite the XML with cached settings. The installer does not kill either process.

## Configuration and portability

The current Lua configuration is validated with Hyprland 0.57.0.

- GTK styling, desktop bindings, optional sections, and the current shell fixes are retained.
- The author's absolute home path in `.bashrc` was replaced with a portable, nonduplicating `$HOME/.local/bin` PATH entry.
- Personal GTK bookmarks, caches, histories, and local backups are excluded.
- The system greeter account is `greeter` instead of the author's user account.
- `legacy/` preserves the old Hyprland `.conf`, hyprpaper configuration, and older Kitty config for reference. These are never installed.
- The original Electron flags file is included; whether it is read depends on the application's launcher and Electron version.

## Verify the installer

```bash
python3 -B -m unittest discover -s tests -v
Hyprland --verify-config -c "$PWD/hypr/hyprland.lua"
```

Installer tests use temporary directories and mocked package/system commands. They do not install anything into your real home or change services.

---

## License

MIT.
Fork it. Modify it. Break it. Own the result.

