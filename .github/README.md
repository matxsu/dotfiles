# dotfiles

Arch Linux dotfiles shared between two machines: `takodana` (ThinkPad T14 Gen 1) and `naboo` (Ryzen 9 5900X, Radeon RX 7800 XT). Tracked with a bare Git repository, no symlink manager.

## Stack

- **Compositor:** niri
- **Bar, notifications, OSD:** waybar, mako, swayosd
- **Launcher and menus:** fuzzel, plus the scripts in `~/.local/bin` (`menu`, `wifi`, `bt`, `vpn`, `tailnet`, `theme`, `fond`)
- **Lock and idle:** hyprlock, hypridle
- **Terminal:** kitty, tmux
- **Shell:** zsh split by topic in `~/.config/zsh`, Starship prompt
- **Editors:** Vim, Neovim (LazyVim)
- **Themes:** `theme` generates the colours of every tool from `~/.config/themes/<name>/palette`

## Layout

```
~/.config/dotfiles/
├── setup.sh
├── hosts/<hostname>/
│   ├── niri.kdl        outputs, machine-only binds and rules
│   └── services        user services to enable
└── packages/
    ├── commun.txt      both machines (+ commun-aur.txt)
    ├── <hostname>.txt  one machine   (+ <hostname>-aur.txt)
    └── labo.txt        optional: security, radio (+ labo-aur.txt)
```

Everything else is shared. `~/.config/niri/host.kdl` is a link to the current machine's `niri.kdl` and is not tracked.

## Install on a fresh Arch

Needs `git`, `sudo`, a user named `matisu` (some configs use absolute paths) and `[multilib]` enabled.

```bash
git clone --bare https://github.com/matxsu/dotfiles.git ~/.dotfiles
git --git-dir=$HOME/.dotfiles show HEAD:.config/dotfiles/setup.sh > /tmp/setup.sh
bash /tmp/setup.sh
```

Add `--lab` for the optional tools. Existing files are moved to `~/.dotfiles-backup/`.

## Daily use

```bash
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dotfiles status
dotfiles add ~/.config/niri/config.kdl
dotfiles commit -m "..."
dotfiles push
```

On the other machine: `dotfiles pull --ff-only`.

## Add a machine

Create `hosts/<hostname>/niri.kdl`, `hosts/<hostname>/services` and `packages/<hostname>.txt`, then run `setup.sh`.

## Not tracked

Secrets, `env.local.zsh`, `local.zsh`, SSH and GPG keys, wayvnc credentials, and system files under `/etc`.
