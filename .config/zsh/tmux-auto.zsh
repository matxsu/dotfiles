# tmux automatique : chaque fenêtre kitty s'ouvre directement dans tmux.
# Créé le 01/12/2026. Sourcé tout en haut de ~/.zshrc (avant oh-my-zsh et fastfetch).
#
# - Reprend une session tmux détachée s'il en existe une, sinon en crée une.
#   Fermer la fenêtre ne perd rien : la session attend la prochaine fenêtre.
# - Détacher (préfixe d) ferme la fenêtre, la session reste en vie.
# - Terminal sans tmux, ponctuellement : NO_TMUX=1 kitty
# - Désactiver : commenter la ligne `source` en haut de ~/.zshrc.
#
# Ne s'applique qu'à un shell interactif, dans un vrai terminal kitty
# (TERM=xterm-kitty ; dans tmux, TERM vaut tmux-256color). Les scripts,
# `zsh -c …` et les outils qui lancent zsh en arrière-plan ne sont pas touchés.

if [[ -o interactive && -t 0 && -t 1 && -z ${ZSH_EXECUTION_STRING:-} \
      && $TERM == xterm-kitty && -z ${NO_TMUX:-} ]] && (( $+commands[tmux] )); then
  () {
    local libre
    # Première session sans client attaché (nom affiché seulement si détachée).
    libre=$(tmux list-sessions -F '#{?session_attached,,#{session_name}}' 2>/dev/null | grep -m1 .)
    # Un kitty lancé depuis tmux hérite de $TMUX : on l'oublie, ce n'est pas un vrai imbriquement.
    unset TMUX TMUX_PANE
    if [[ -n $libre ]]; then
      exec tmux attach-session -t "=$libre"
    else
      # Premier panneau d'une nouvelle session : fastfetch s'y affiche (voir ~/.zshrc),
      # les panneaux et fenêtres créés ensuite restent sobres.
      exec tmux new-session "FASTFETCH_ACCUEIL=1 exec zsh -l"
    fi
  }
fi
