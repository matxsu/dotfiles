# ~/.config/zsh/touches.zsh — raccourcis clavier de la ligne de commande.
# Règle : aucune touche par défaut de zsh n'est remplacée ; on n'ajoute que des
# touches libres (vérifié : toutes « undefined-key » dans un zsh vierge).
# Liste complète en vigueur : `bindkey` ; une touche : `bindkey '^X^E'`.

# Mode emacs EXPLICITE. Sans cette ligne, zsh passe en mode vi dès que $EDITOR
# contient « vi » (c'est le cas : EDITOR=vim). oh-my-zsh le faisait pour toi.
bindkey -e

# Touches de navigation du terminal (kitty, tmux) : rien par défaut dans zsh.
() {
  local s
  for s in '^[[H' '^[OH' '^[[1~' '^[[7~'; do bindkey $s beginning-of-line; done  # Début
  for s in '^[[F' '^[OF' '^[[4~' '^[[8~'; do bindkey $s end-of-line; done        # Fin
}
bindkey '^[[3~'    delete-char          # Suppr
bindkey '^[[3;5~'  kill-word            # Ctrl-Suppr : efface le mot suivant
bindkey '^[[1;5C'  forward-word         # Ctrl-→
bindkey '^[[1;5D'  backward-word        # Ctrl-←
bindkey '^[[Z'     reverse-menu-complete  # Maj-Tab : reculer dans le menu

# Ctrl-X Ctrl-E : éditer la ligne en cours dans $EDITOR (même touche que bash).
# Idéal pour une longue commande : on l'écrit dans vim, :wq l'exécute.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Flèches ↑/↓ : recherche dans l'historique selon le début déjà tapé.
# (déjà en place via omarchy-steal.zsh ; repris ici à l'identique)
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search     # ↑
bindkey '^[OA' up-line-or-beginning-search     # ↑ (mode application)
bindkey '^[[B' down-line-or-beginning-search   # ↓
bindkey '^[OB' down-line-or-beginning-search   # ↓ (mode application)

# Officiels à connaître (80/20, mode emacs) :
#   Ctrl-A / Ctrl-E    début / fin de ligne        Alt-B / Alt-F   mot précédent / suivant
#   Ctrl-W             efface le mot précédent     Ctrl-U          efface toute la ligne
#   Ctrl-K             efface jusqu'à la fin       Ctrl-Y          recolle ce qui a été effacé
#   Ctrl-_             annuler                      Alt-.           dernier argument de la commande précédente
#   Ctrl-L             efface l'écran              Ctrl-R          historique (fzf)
#   → ou Ctrl-F        accepte la suggestion grise (autosuggestions) ; Alt-F : un mot seulement
