# Hyprland Configuration - Fast. Functional. No Bullshit.

A minimal, keyboard-first Hyprland setup built for speed, clarity, and control.

This is not a showcase rice.  
This is a workstation that prioritizes **visibility, intent, and muscle memory** over softness or novelty.

Everything here exists because it serves a purpose. Nothing is themed “just because.”

Inspired by **Half-Life** and **Black Mesa** - industrial, utilitarian, and hostile to ambiguity.

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/183aee99-5d09-40e5-ac4a-e8e9249ed6c8" />
<img width="1920" height="1023" alt="image" src="https://github.com/user-attachments/assets/6c2564e7-648d-4eb5-9769-464565c295b8" />
<img width="1009" height="550" alt="image" src="https://github.com/user-attachments/assets/d2924165-9698-41bc-b99c-fb5b48dc6cff" />


---
## Table of Contents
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

---

## Keybindings

### Launch / Session
| Keybind            | Action                     |
|--------------------|----------------------------|
| Super + Enter      | Launch terminal (Kitty)    |
| Super + Space      | App launcher (Wofi)        |
| Super + Shift + Q  | Close active window        |
| Super + Shift + R  | Reload Hyprland config     |

---

### Focus Movement
*(IJKL, not arrows. This is intentional.)*

| Keybind      | Action         |
|--------------|----------------|
| Super + J    | Focus left     |
| Super + L    | Focus right    |
| Super + I    | Focus up       |
| Super + K    | Focus down     |

---

### Window Movement
| Keybind            | Action              |
|--------------------|---------------------|
| Super + Shift + J  | Move window left    |
| Super + Shift + L  | Move window right   |
| Super + Shift + I  | Move window up      |
| Super + Shift + K  | Move window down    |

---

### Layout
| Keybind            | Action                     |
|--------------------|----------------------------|
| Super + F          | Fullscreen (tiled)         |
| Super + Shift + F  | Toggle floating             |

---

### Workspaces
| Keybind              | Action                      |
|----------------------|-----------------------------|
| Super + 1–9          | Switch to workspace 1–9     |
| Super + 0            | Switch to workspace 10      |
| Super + Shift + 1–9  | Move window to workspace    |
| Super + Shift + 0    | Move window to workspace 10 |

---

### Screenshots
| Keybind        | Action                    |
|----------------|---------------------------|
| Print          | Fullscreen → Swappy       |
| Shift + Print  | Selection → Swappy        |

---

### Audio (PipeWire)
| Keybind              | Action       |
|----------------------|--------------|
| XF86AudioRaiseVolume | Volume +5%   |
| XF86AudioLowerVolume | Volume −5%   |
| XF86AudioMute        | Toggle mute  |
| XF86AudioMicMute     | Toggle mic   |

---

### Mouse (Optional)
| Input               | Action        |
|---------------------|---------------|
| Super + Left Click  | Move window   |
| Super + Right Click | Resize window |

---

## Installation

Clone the repo:

```sh
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
````

Run the installer:

```sh
./scripts/install.sh
```

The script will:

* Install only packages required by this repository
* Symlink configs into `~/.config`
* Install ReGreet configs into `/etc/greetd`
* Enable and start `greetd`

Reboot when finished.

If something breaks, you’re expected to read the script and fix it.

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

The install script will fail if these files are missing.

You will use greetd.
You will not use SDDM.
You will like it.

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

## License

MIT.
Fork it. Modify it. Break it. Own the result.

