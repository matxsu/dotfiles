#!/usr/bin/env bash
# Install or refresh these dotfiles on an Arch machine.
#
#   setup.sh [--host NAME] [--no-packages] [--lab]
#
#   --host NAME     use hosts/NAME instead of the current hostname
#   --no-packages   only check out files, link host files and enable user services
#   --lab           also install the optional security/radio package lists
#
# Safe to run again. Files that would be overwritten are moved to ~/.dotfiles-backup/.
set -euo pipefail

GIT_DIR_DOTS="$HOME/.dotfiles"
META="$HOME/.config/dotfiles"
host="$(uname -n)"
packages=1
lab=0

while [ $# -gt 0 ]; do
    case "$1" in
        --host)
            host="${2:?--host needs a name}"
            shift
            ;;
        --no-packages) packages=0 ;;
        --lab) lab=1 ;;
        -h | --help)
            sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "unknown option: $1" >&2
            exit 2
            ;;
    esac
    shift
done

[ "$(id -u)" != 0 ] || { echo "run this as your user, not root" >&2; exit 1; }
[ -d "$GIT_DIR_DOTS" ] || { echo "missing $GIT_DIR_DOTS: clone the repository first (see README)" >&2; exit 1; }

dots() { git --git-dir="$GIT_DIR_DOTS" --work-tree="$HOME" "$@"; }

dots cat-file -e "HEAD:.config/dotfiles/hosts/$host/niri.kdl" 2>/dev/null || {
    echo "no hosts/$host in this repository. Known hosts:" >&2
    dots ls-tree --name-only HEAD:.config/dotfiles/hosts >&2
    exit 1
}

# A fresh bare clone has no index: only then are files checked out.
if [ ! -f "$GIT_DIR_DOTS/index" ]; then
    echo "==> Checking out dotfiles"
    backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    while IFS= read -r -d '' file; do
        if [ -e "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
            mkdir -p "$backup/$(dirname "$file")"
            mv "$HOME/$file" "$backup/$file"
            echo "    kept a copy of $file"
        fi
    done < <(dots ls-tree -r -z --name-only HEAD)
    dots checkout
    dots config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
    if dots fetch -q origin; then
        branch="$(dots symbolic-ref --short HEAD)"
        dots branch -q --set-upstream-to="origin/$branch"
    else
        echo "    could not fetch from origin, continuing"
    fi
fi
dots config status.showUntrackedFiles no
dots config core.excludesFile "$HOME/.dotfiles.gitignore"

echo "==> Host: $host"
ln -sfn "../dotfiles/hosts/$host/niri.kdl" "$HOME/.config/niri/host.kdl"

list() { cat "$@" 2>/dev/null | sed 's/#.*//' | awk 'NF { print $1 }' | sort -u; }

if [ "$packages" = 1 ]; then
    repo_lists=("$META/packages/commun.txt" "$META/packages/$host.txt")
    aur_lists=("$META/packages/commun-aur.txt" "$META/packages/$host-aur.txt")
    if [ "$lab" = 1 ]; then
        repo_lists+=("$META/packages/labo.txt")
        aur_lists+=("$META/packages/labo-aur.txt")
    fi

    grep -q '^\[multilib\]' /etc/pacman.conf || {
        echo "enable [multilib] in /etc/pacman.conf first (Steam and lib32 packages need it)" >&2
        exit 1
    }
    echo "==> Packages"
    sudo pacman -Syu
    mapfile -t missing < <(comm -23 <(list "${repo_lists[@]}") <(pacman -Slq | sort -u))
    [ ${#missing[@]} -eq 0 ] || echo "    not in the enabled repositories, skipped: ${missing[*]}"
    mapfile -t wanted < <(comm -12 <(list "${repo_lists[@]}") <(pacman -Slq | sort -u))
    sudo pacman -S --needed "${wanted[@]}"

    if ! command -v paru >/dev/null; then
        echo "==> Building paru"
        build="$(mktemp -d)"
        git clone -q https://aur.archlinux.org/paru.git "$build/paru"
        (cd "$build/paru" && makepkg -si)
        rm -rf "$build"
    fi
    mapfile -t aur < <(list "${aur_lists[@]}")
    [ ${#aur[@]} -eq 0 ] || paru -S --needed "${aur[@]}"
fi

echo "==> User services"
if systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload
    while IFS= read -r unit; do
        systemctl --user enable "$unit" || echo "    could not enable $unit"
    done < <(list "$META/hosts/$host/services")
else
    echo "    no user session here: log in and run this again with --no-packages"
fi

if command -v niri >/dev/null; then
    niri validate
fi

echo "==> Done. Machine-only variables and aliases go in ~/.config/zsh/env.local.zsh and local.zsh."
