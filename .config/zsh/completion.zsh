# ~/.config/zsh/completion.zsh — complétion (Tab).

[[ -d $ZSH_CACHE_DIR ]] || mkdir -p $ZSH_CACHE_DIR

# Couleurs de fichiers (LS_COLORS) : utilisées par la complétion, fd, eza.
# Calculées une fois par dircolors puis gardées en cache.
[[ -n $LS_COLORS ]] || _zcache dircolors dircolors dircolors -b

# --- Initialisation ----------------------------------------------------------
# Le gros du coût d'un zsh tient dans compinit. On garde sa « carte » des
# complétions (zcompdump) dans le cache, et on ne fait la vérification complète
# (nouvelles complétions installées, contrôle des droits) qu'une fois par jour.
# Après l'installation d'un paquet, `reload -c` force la reconstruction.
zmodload zsh/complist
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump=$ZSH_CACHE_DIR/zcompdump-$ZSH_VERSION
  if [[ ! -s $dump || -n $dump(#qN.mh+24) ]]; then
    compinit -d $dump && command touch $dump
  else
    compinit -C -d $dump
  fi
  # version compilée, plus rapide à charger
  [[ $dump.zwc -nt $dump ]] || zcompile -R -- $dump.zwc $dump
}

# --- Comportement ------------------------------------------------------------
unsetopt menu_complete      # pas de sélection automatique de la 1re proposition
setopt auto_menu            # 2e Tab : menu des propositions
setopt complete_in_word     # compléter aussi au milieu d'un mot
setopt always_to_end        # curseur en fin de mot après complétion

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path $ZSH_CACHE_DIR/compcache
# Insensible à la casse, puis « f.b » → « foo.bar », puis sous-chaîne
# (mêmes règles qu'omarchy-steal.zsh, qui les redéfinit à l'identique).
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select                     # menu navigable aux flèches
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}  # couleurs comme ls
zstyle ':completion:*' group-name ''                   # propositions groupées…
zstyle ':completion:*:descriptions' format '%F{blue}-- %d --%f'   # …et titrées
zstyle ':completion:*:warnings' format '%F{red}-- aucune correspondance --%f'
zstyle ':completion:*' squeeze-slashes true            # a//b → a/b
zstyle ':completion:*:manuals' separate-sections true  # man : sections séparées
# kill <Tab> : liste lisible de TES processus
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"
zstyle ':completion:*:*:kill:*' menu yes select
