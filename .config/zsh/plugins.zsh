# ~/.config/zsh/plugins.zsh — plugins zsh fournis par les paquets Arch
# (mis à jour par pacman avec le reste du système). Chargé EN DERNIER par ~/.zshrc.
# Un plugin absent est ignoré sans erreur.

: ${ZSH_PLUGINS_DIR:=/usr/share/zsh/plugins}

# --- fzf-tab (optionnel, AUR « fzf-tab ») : menu de complétion Tab dans fzf ----
# Doit venir après compinit et avant les deux plugins suivants.
if [[ -r $ZSH_PLUGINS_DIR/fzf-tab/fzf-tab.plugin.zsh ]]; then
  source $ZSH_PLUGINS_DIR/fzf-tab/fzf-tab.plugin.zsh
  zstyle ':completion:*' menu no                      # fzf remplace le menu de zsh
  zstyle ':completion:*:descriptions' format '[%d]'   # groupes nommés dans fzf
  zstyle ':fzf-tab:*' use-fzf-default-opts yes        # mêmes couleurs que fzf
  zstyle ':fzf-tab:*' switch-group '<' '>'            # changer de groupe
  zstyle ':fzf-tab:complete:(cd|zd|z|ls|eza):*' fzf-preview \
    'eza -1 --color=always --group-directories-first $realpath'
fi

# --- Suggestions grises tirées de l'historique ------------------------------------
# Accepter : → ou Ctrl-F (ou Fin) ; un mot seulement : Alt-F.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40     # pas de suggestion sur les lignes très longues
[[ -r $ZSH_PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh ]] \
  && source $ZSH_PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh

# --- Coloration de la ligne de commande (TOUJOURS le dernier) --------------------
# Commande inconnue en rouge avant même d'appuyer sur Entrée.
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
[[ -r $ZSH_PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] \
  && source $ZSH_PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
