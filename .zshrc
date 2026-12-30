# ~/.zshrc — point d'entrée court. Tout le réglage vit dans ~/.config/zsh/*.zsh,
# un fichier par sujet, chargés dans l'ordre ci-dessous. zsh « pur » : pas
# d'oh-my-zsh ni de gestionnaire de plugins (plugins fournis par les paquets Arch).
# Mesurer le démarrage : voir le rapport (outils/bench.zsh).

# tmux automatique dans kitty (voir le fichier pour les détails). À garder EN PREMIER.
[ -f "$HOME/.config/zsh/tmux-auto.zsh" ] && source "$HOME/.config/zsh/tmux-auto.zsh"

# Dossier de la config zsh (surchargeable pour tester une autre version)
ZCONF=${ZCONF:-${XDG_CONFIG_HOME:-$HOME/.config}/zsh}

# Filet de sécurité : env.zsh est normalement déjà chargé par ~/.zshenv
(( ${+_ZSH_ENV_CHARGE} )) || { [[ -r $ZCONF/env.zsh ]] && source $ZCONF/env.zsh; }

# _zcache <nom> <binaire> <commande…> : exécute une commande d'initialisation
# (`starship init`, `fzf --zsh`…) UNE fois, garde sa sortie dans le cache et la
# relit ensuite. Le cache est régénéré tout seul quand le binaire est mis à jour.
# Tout vider : `reload -c`.
_zcache() {
  local nom=$1 bin=${commands[$2]} f=$ZSH_CACHE_DIR/init-$1.zsh
  shift 2
  [[ -n $bin ]] || return 1
  if [[ ! -s $f || $bin -nt $f ]]; then
    "$@" >| $f 2>/dev/null || { command rm -f -- $f $f.zwc; return 1; }
    zcompile -R -- $f.zwc $f    # version précompilée, lue en priorité par source
  fi
  source $f
}

# Modules, dans l'ordre. Les fonctions passent AVANT les alias : ainsi `cp`, `rm`,
# `cat`… gardent leur sens d'origine à l'intérieur des fonctions.
for _m in options historique completion touches cles outils fonctions alias; do
  [[ -r $ZCONF/$_m.zsh ]] && source $ZCONF/$_m.zsh
done
unset _m

# Pépites piquées à Omarchy (EDITOR, n, ff/eff/sff, zd, t, open, compress,
# tdl/tds/tsl, minuteurs, vr…) : fichier conservé tel quel.
[[ -r $ZCONF/omarchy-steal.zsh ]] && source $ZCONF/omarchy-steal.zsh

# Réglages propres à ce poste (non versionné ; modèle : local.zsh.exemple)
[[ -r $ZCONF/local.zsh ]] && source $ZCONF/local.zsh

# Plugins EN DERNIER (ils enveloppent les widgets définis avant eux)
[[ -r $ZCONF/plugins.zsh ]] && source $ZCONF/plugins.zsh

# fastfetch à l'ouverture d'un terminal (comportement inchangé).
#   - seulement en shell interactif
#   - pas quand zsh est lancé pour exécuter une commande (ex: `zsh -ic pkg` du bind niri)
#   - dans tmux : seulement au premier panneau d'une nouvelle session ouverte par
#     kitty (marqueur FASTFETCH_ACCUEIL posé par ~/.config/zsh/tmux-auto.zsh),
#     pas à chaque nouveau panneau ou fenêtre
if [[ -o interactive && -z ${ZSH_EXECUTION_STRING:-} && ( -z $TMUX || -n ${FASTFETCH_ACCUEIL:-} ) ]] && command -v fastfetch >/dev/null; then
  fastfetch
fi
unset FASTFETCH_ACCUEIL

# opencode
export PATH=/home/matisu/.opencode/bin:$PATH
