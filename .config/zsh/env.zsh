# ~/.config/zsh/env.zsh — variables d'environnement, chargé par ~/.zshenv
# (donc par TOUS les zsh, scripts compris). Que des affectations : aucun
# programme lancé, rien d'affiché.
#
# Règle : rien de propre à ce poste n'est écrit en dur ailleurs. Chaque chemin
# ou choix a ici une valeur par défaut, du type ${VAR:=défaut} ; pour la changer,
# on la définit dans env.local.zsh (non versionné), lu AVANT ces défauts.

typeset -g _ZSH_ENV_CHARGE=1   # repère (non exporté) pour ~/.zshrc

# --- Dossiers standard XDG ---------------------------------------------------
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$HOME/.cache}
export XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
export XDG_STATE_HOME=${XDG_STATE_HOME:-$HOME/.local/state}
# Dossiers « utilisateur » (Téléchargements, Documents, Projets…) : xdg-user-dirs
# les décrit dans un fichier au format shell ; on le lit sans lancer de programme.
[[ -r $XDG_CONFIG_HOME/user-dirs.dirs ]] && source $XDG_CONFIG_HOME/user-dirs.dirs

# --- Config zsh elle-même ----------------------------------------------------
: ${ZCONF:=$XDG_CONFIG_HOME/zsh}          # ce dossier
: ${ZSH_CACHE_DIR:=$XDG_CACHE_HOME/zsh}   # cache de complétion, init en cache
: ${ZSH_STATE_DIR:=$XDG_STATE_HOME/zsh}   # état (réservé)

# --- Réglages propres au poste (lus avant les défauts ci-dessous) ------------
[[ -r $ZCONF/env.local.zsh ]] && source $ZCONF/env.local.zsh

# --- PATH (sans doublons) ----------------------------------------------------
typeset -U path PATH fpath FPATH
path=($HOME/.local/bin $path)

# --- Éditeur (même logique qu'omarchy-steal.zsh : vim, repli nvim) ----------
if (( $+commands[vim] )); then export EDITOR=vim; else export EDITOR=nvim; fi
export VISUAL=$EDITOR SUDO_EDITOR=$EDITOR

# --- Pager -------------------------------------------------------------------
# less : couleurs (-R), quitte si tout tient à l'écran (-F), recherche insensible
# à la casse sauf majuscule (-i), position dans le fichier (-M).
export PAGER=${PAGER:-less}
export LESS=${LESS:-'-R -F -i -M'}

# --- Dossiers de travail (raccourcis ~projets, ~src, ~notes : voir alias.zsh) --
export PROJETS_DIR=${PROJETS_DIR:-${XDG_PROJECTS_DIR:-$HOME/Projects}}
export SRC_DIR=${SRC_DIR:-$HOME/src}
export NOTES_DIR=${NOTES_DIR:-${XDG_DOCUMENTS_DIR:-$HOME/Documents}/Obsidian-Vault}
export DL_DIR=${DL_DIR:-${XDG_DOWNLOAD_DIR:-$HOME/Downloads}}

# --- Choix d'outils ----------------------------------------------------------
export AUR_HELPER=${AUR_HELPER:-yay}                  # yay ou paru (maj, arch-news)
export DOTFILES_GIT_DIR=${DOTFILES_GIT_DIR:-$HOME/.dotfiles}   # dépôt nu des dotfiles
export KIT_SERVEUR_DIR=${KIT_SERVEUR_DIR:-$XDG_CONFIG_HOME/kit-serveur}
# Liste de mots pour genphrase quand xkcdpass est absent (liste EFF, voir a-lancer.sh)
export GEN_LISTE_MOTS=${GEN_LISTE_MOTS:-$XDG_DATA_HOME/wordlists/eff_large_wordlist.txt}
# Chiffrement rapide (chiffre/dechiffre) : vide = age s'il est installé, sinon gpg
export CHIFFRE_OUTIL=${CHIFFRE_OUTIL:-}
# Services web utilisés par monip et meteo (vide = ville devinée par wttr.in)
export MONIP_URL=${MONIP_URL:-https://ifconfig.me/ip}
export METEO_VILLE=${METEO_VILLE:-}
