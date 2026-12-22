# Pépites piquées à Omarchy (basecamp/omarchy, branche quattro), adaptées zsh.
# Sourcé depuis ~/.zshrc. Tout est ici pour rester réversible (supprime la ligne
# source dans .zshrc, ou ce fichier, pour tout annuler).

# --- Éditeur ----------------------------------------------------------------
# vim préféré depuis le 01/12/2026 (config : ~/.config/vim/vimrc).
# Repli automatique sur nvim tant que vim n'est pas installé.
# nvim + LazyVim restent en place : remplacer vim par nvim ici suffit pour revenir.
if (( $+commands[vim] )); then export EDITOR="vim"; else export EDITOR="nvim"; fi
export VISUAL="$EDITOR"
export SUDO_EDITOR="$EDITOR"

# Raccourci éditeur : `n` seul ouvre le dossier courant, `n <fichiers>` les ouvre.
n() { if (( $# == 0 )); then command $EDITOR .; else command $EDITOR "$@"; fi; }

# --- Minuteurs (termdown, voir `minuteur --help`) -------------------------------
alias mt='minuteur'               # mt 10m thé · mt 18:00 fin de journée · mt ici 5m
alias pomo='minuteur pomodoro'    # pomo · pomo 50 10
alias chrono='minuteur chrono'
alias horloge='minuteur horloge'

# --- Verrouillages (voir `verrou --help`) ---------------------------------------
alias vr='verrou'                 # vr : interface · vr session 50 10 3 · vr off / vr on

# --- Navigateur de fichiers fzf (ff / eff / sff) ----------------------------
# ff : fzf avec aperçu — image via kitty icat, sinon bat.
if [[ $TERM == xterm-kitty ]]; then
  alias ff="fzf --preview 'case \$(file --mime-type -b {}) in image/*) kitty icat --clear --transfer-mode=memory --stdin=no --place=\${FZF_PREVIEW_COLUMNS}x\${FZF_PREVIEW_LINES}@0x0 {} ;; *) bat --style=numbers --color=always {} ;; esac'"
else
  alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
fi
# eff : choisir un fichier avec ff et l'ouvrir dans l'éditeur.
alias eff='$EDITOR "$(ff)"'
# sff : choisir un fichier (le plus récent en haut) et l'envoyer en scp.
sff() {
  if (( $# == 0 )); then echo "Usage: sff <destination>  (ex: sff host:/tmp/)"; return 1; fi
  local file
  file=$(find . -type f -printf '%T@\t%p\n' | sort -rn | cut -f2- | ff) \
    && [[ -n $file ]] && scp "$file" "$1"
}

# --- Confort : zd (cd via zoxide), t (tmux), open, compress -----------------
if command -v zoxide >/dev/null; then
  alias cd="zd"
  zd() {
    if (( $# == 0 )); then
      builtin cd ~ || return
    elif [[ -d $1 ]]; then
      builtin cd "$1" || return
    else
      z "$@" || { echo "Error: Directory not found"; return 1; }
      printf "\U000F17A9 "; pwd
    fi
  }
fi

# t : attache la session tmux "Work", ou la crée.
alias t='tmux attach || tmux new -s Work'

# open : ouvre avec l'app par défaut, détaché du shell.
open() ( xdg-open "$@" >/dev/null 2>&1 & )

# compress / decompress : tar.gz express.
compress() { tar -czf "${1%/}.tar.gz" "${1%/}"; }
alias decompress="tar -xzf"

# --- Layouts tmux de dev (tdl / tds / tsl) ----------------------------------
# Adaptés à tes outils ($EDITOR, claude ; hunk/gum absents).

# tdl : layout éditeur (gauche) + IA (droite) + terminal (bas).
# Usage : tdl <commande_ia> [<seconde_ia>]     ex: tdl claude   |   tdl claude claude
tdl() {
  [[ -z $1 ]] && { echo "Usage: tdl <ia> [<ia2>]   (ex: tdl claude)"; return 1; }
  [[ -z $TMUX ]] && { echo "Lance tmux d'abord pour utiliser tdl."; return 1; }
  local current_dir="$PWD" editor_pane ai_pane ai2_pane ai="$1" ai2="$2"
  editor_pane="$TMUX_PANE"
  tmux rename-window -t "$editor_pane" "$(basename "$current_dir")"
  tmux split-window -v -p 15 -t "$editor_pane" -c "$current_dir"
  ai_pane=$(tmux split-window -h -p 30 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')
  if [[ -n $ai2 ]]; then
    ai2_pane=$(tmux split-window -v -t "$ai_pane" -c "$current_dir" -P -F '#{pane_id}')
    tmux send-keys -t "$ai2_pane" "$ai2" C-m
  fi
  tmux send-keys -t "$ai_pane" "$ai" C-m
  tmux send-keys -t "$editor_pane" "$EDITOR ." C-m
  tmux select-pane -t "$editor_pane"
}

# tds : "square" — éditeur, diff en watch, terminal, claude.
# Usage : tds
tds() {
  [[ -n $1 ]] && { echo "Usage: tds"; return 1; }
  [[ -z $TMUX ]] && { echo "Lance tmux d'abord pour utiliser tds."; return 1; }
  local current_dir="$PWD" editor_pane diff_pane terminal_pane tool_pane
  editor_pane="$TMUX_PANE"
  tmux rename-window -t "$editor_pane" "$(basename "$current_dir")"
  terminal_pane=$(tmux split-window -v -p 50 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')
  diff_pane=$(tmux split-window -h -p 50 -t "$editor_pane" -c "$current_dir" -P -F '#{pane_id}')
  tool_pane=$(tmux split-window -h -p 50 -t "$terminal_pane" -c "$current_dir" -P -F '#{pane_id}')
  tmux send-keys -t "$editor_pane" -l "$EDITOR ."; tmux send-keys -t "$editor_pane" C-m
  # hunk absent → git diff en watch coloré (2s). Remplace par `hunk diff --watch` si tu l'installes.
  tmux send-keys -t "$diff_pane" -l "watch -c -n 2 'git -c color.ui=always diff'"; tmux send-keys -t "$diff_pane" C-m
  tmux send-keys -t "$tool_pane" -l "claude"; tmux send-keys -t "$tool_pane" C-m
  tmux select-pane -t "$editor_pane"
}

# tsl : "swarm" — N panes en tuile lançant tous la même commande (top pour l'IA).
# Usage : tsl <nombre_de_panes> <commande>     ex: tsl 4 claude
tsl() {
  [[ -z $1 || -z $2 ]] && { echo "Usage: tsl <n> <commande>   (ex: tsl 4 claude)"; return 1; }
  [[ -z $TMUX ]] && { echo "Lance tmux d'abord pour utiliser tsl."; return 1; }
  local count="$1" cmd="$2" current_dir="$PWD"
  local -a panes=("$TMUX_PANE")
  tmux rename-window -t "$TMUX_PANE" "$(basename "$current_dir")"
  while (( ${#panes[@]} < count )); do
    local new_pane
    new_pane=$(tmux split-window -h -t "${panes[-1]}" -c "$current_dir" -P -F '#{pane_id}')
    panes+=("$new_pane")
    tmux select-layout -t "${panes[1]}" tiled
  done
  local pane
  for pane in "${panes[@]}"; do tmux send-keys -t "$pane" "$cmd" C-m; done
  tmux select-pane -t "${panes[1]}"
}

# --- Man pages colorées avec bat (de default/bash/envs) ---------------------
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"
# ansi = bat suit les 16 couleurs du terminal (agnostique au thème Noctalia).
# Retire cette ligne si tu préfères garder le thème par défaut de bat pour `cat`.
export BAT_THEME=ansi

# --- Historique ↑/↓ intelligent (équivalent de leur inputrc) ----------------
# Les flèches filtrent l'historique selon ce qui est déjà tapé avant le curseur.
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search      # Flèche haut
bindkey '^[[B' down-line-or-beginning-search    # Flèche bas
[[ -n ${terminfo[kcuu1]} ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n ${terminfo[kcud1]} ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search

# --- Complétion insensible à la casse + menu Tab/Shift-Tab ------------------
# (compinit est déjà lancé par oh-my-zsh ; ces zstyle s'appliquent ensuite.)
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select                     # menu navigable
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}  # couleurs comme ls
bindkey '^[[Z' reverse-menu-complete                   # Shift-Tab = reculer
