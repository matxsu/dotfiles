# ~/.config/zsh/outils.zsh — intégration des outils : fzf, zoxide, starship, gpg.
# Les scripts d'initialisation sont gardés en cache par _zcache (voir ~/.zshrc) :
# un outil absent est simplement ignoré.

# --- fzf : Ctrl-R (historique), Ctrl-T (fichier), Alt-C (aller dans un dossier) -
# Recherche via fd : fichiers cachés inclus, .gitignore respecté, .git exclu.
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
# Couleurs : les 16 couleurs du terminal, donc celles du thème (comme bat et vim).
export FZF_DEFAULT_OPTS='--layout=reverse --info=inline-right --color=16'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_CTRL_T_OPTS="--preview '[[ -d {} ]] && eza --tree --level=1 --color=always {} || bat --color=always --style=numbers --line-range=:300 {}' --bind 'ctrl-/:toggle-preview'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"
# Ctrl-R : Ctrl-Y copie la commande choisie au lieu de l'exécuter
export FZF_CTRL_R_OPTS="--bind 'ctrl-y:execute-silent(echo -n {2..} | wl-copy)+abort' --header 'Entrée : coller   Ctrl-Y : copier'"
# `vim **<Tab>`, `cd **<Tab>` : même moteur fd
_fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1"; }
_fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1"; }
_zcache fzf fzf fzf --zsh

# --- zoxide : `z motif` saute au dossier le plus fréquenté, `zi` choisit via fzf -
# (`cd` passe par zoxide grâce à la fonction zd d'omarchy-steal.zsh)
_zcache zoxide zoxide zoxide init zsh

# --- starship : l'invite (palette gérée par la commande `theme`) --------------
_zcache starship starship starship init zsh --print-full-init

# --- gpg : saisie de la phrase de passe dans le terminal courant --------------
export GPG_TTY=$TTY
