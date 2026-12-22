# ~/.config/zsh/alias.zsh — alias par catégorie.
# Commandes standard redéfinies (marquées [REDÉFINIT] ci-dessous) : ls, cat, cp,
# mv, rm, grep, sudo. Pour la commande d'origine : `command ls`, ou `\ls`.
# Voir d'où vient un nom : `type ls` ; tous les alias : `alias`.

# =============================================================================
# Navigation
# =============================================================================
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'                 # dossier précédent
alias d='dirs -v'                 # dossiers récents numérotés ; y aller : cd -<n>
# Dossiers nommés : `cd ~projets`, `cp x ~notes/`, et Tab les complète.
() {
  local nom chemin
  for nom chemin in projets "$PROJETS_DIR" src "$SRC_DIR" notes "$NOTES_DIR" \
                    dl "$DL_DIR" conf "$XDG_CONFIG_HOME" zconf "$ZCONF"; do
    [[ -d $chemin ]] && hash -d $nom=$chemin
  done
}

# =============================================================================
# Fichiers (eza, bat)
# =============================================================================
alias ls='eza --group-directories-first'              # [REDÉFINIT] ls -> eza (déjà le cas)
alias l='eza -la --group-directories-first'           # tout, en liste (ex-`l` d'oh-my-zsh)
alias ll='eza -l --group-directories-first --git'     # liste + état git
alias la='eza -la --group-directories-first --git'    # liste, fichiers cachés compris
alias lt='eza --tree --level=2 --group-directories-first'   # arbre (lt -L 3 pour plus)
alias cat='bat --paging=never'                        # [REDÉFINIT] cat -> bat (déjà le cas ;
                                                      # en tube, bat se comporte comme cat)
alias cp='cp -i'                  # [REDÉFINIT] demande avant d'écraser un fichier
alias mv='mv -i'                  # [REDÉFINIT] idem
alias rm='rm -I'                  # [REDÉFINIT] une seule question si > 3 fichiers ou -r
alias grep='grep --color=auto'    # [REDÉFINIT] couleurs seulement (comme oh-my-zsh)
alias md='mkdir -p'
alias dfh='df -h -x tmpfs -x devtmpfs -x efivarfs'    # espace disque, sans les pseudo-FS
alias duh='du -h -d1 2>/dev/null | sort -h'           # taille des sous-dossiers, triée
alias copie='wl-copy'             # echo x | copie
alias colle='wl-paste'

# =============================================================================
# Git (aucun alias git d'oh-my-zsh n'apparaissait dans ton historique : jeu réduit)
# =============================================================================
alias g='git'
alias gst='git status -sb'        # (pas `gs` : c'est ghostscript)
alias ga='git add'
alias gap='git add -p'            # ajouter morceau par morceau, en relisant
alias gcm='git commit'            # (pas `gc` : c'est un outil de graphviz)
alias gd='git diff'
alias gds='git diff --staged'     # ce qui partira au prochain commit
alias gl='git log --oneline --graph --decorate -n 20'
alias gla='git log --oneline --graph --decorate --all'
alias gp='git push'
alias gpl='git pull --ff-only'    # refuse les fusions surprises
alias gsw='git switch'
alias gundo='git reset --soft HEAD~1'   # annule le dernier commit, garde les changements
alias lg='lazygit'
# Dépôt nu des dotfiles (README de ton dépôt). [REDÉFINIT] /usr/bin/dotfiles, outil
# Python sans rapport (paquet « dotfiles ») qui répondait à tes `dotfiles status`.
alias dotfiles='git --git-dir=$DOTFILES_GIT_DIR --work-tree=$HOME'

# =============================================================================
# Docker (pas `dc` : c'est la calculatrice standard)
# =============================================================================
alias dk='docker'
alias dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
alias dpsa='docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
alias dimg='docker images'
alias dco='docker compose'
alias dcup='docker compose up -d'
alias dcdn='docker compose down'
alias dclog='docker compose logs -f --tail=100'
alias dcps='docker compose ps'
alias dnettoie='docker system prune'      # demande confirmation ; ajouter -a pour tout
alias lzd='lazydocker'
# dsh : shell dans un conteneur (fonctions.zsh)

# =============================================================================
# systemd / journal
# =============================================================================
alias sc='systemctl'
alias scu='systemctl --user'
alias scs='systemctl status'
alias scf='systemctl --failed; systemctl --user --failed'   # unités en échec
alias jf='journalctl -f'                  # journal en direct
alias jfu='journalctl -f -u'              # jfu docker : une unité en direct
alias jerr='journalctl -b -p err'         # erreurs depuis le démarrage
alias jprec='journalctl -b -1 -p warning' # démarrage PRÉCÉDENT (après un plantage)
alias jtaille='journalctl --disk-usage'
alias demarrage='systemd-analyze && systemd-analyze blame | head -n 15'

# =============================================================================
# Paquets (maj, purge-orphelins, nettoie-cache : fonctions.zsh ; `pkg` : ta TUI)
# =============================================================================
alias orphelins='pacman -Qdtq'
alias arch-news='$AUR_HELPER -Pw'
alias pac-qui='pacman -Qo'                # pac-qui /usr/bin/x : quel paquet l'a installé
alias pac-explicites='pacman -Qqe'        # paquets installés volontairement
alias pac-recents="grep -a '\[ALPM\] \(installed\|upgraded\|removed\)' /var/log/pacman.log | tail -n 30"
alias pac-gros="LC_ALL=C pacman -Qi | awk '/^Name/{n=\$3} /^Installed Size/{print \$4\$5, n}' | sort -h | tail -n 20"
alias pacnew='pacdiff -o'                 # .pacnew/.pacsave en attente (fusion : sudo pacdiff)

# =============================================================================
# Réseau (port, monip, serveur-http : fonctions.zsh)
# =============================================================================
alias ipa='ip -c -br addr'                # adresses, une ligne par interface
alias ipr='ip -c route'
alias ports='ss -tulpn'                   # ports en écoute (sudo ports : tous les processus)
alias sudo='sudo '                        # [REDÉFINIT] l'espace finale permet `sudo <alias>`

# =============================================================================
# Sécurité (genpass, genphrase, genid, genuuid, empreinte, chiffre : fonctions.zsh)
# =============================================================================
# genuser — gardé À L'IDENTIQUE. Produit 32 caractères hexadécimaux (0-9a-f),
# ex. « 9f1c0e…b4 » : 32 octets aléatoires -> base64 -> MD5. Aléa effectif : 128 bits
# (la sortie de MD5), donc très solide comme jeton, mais peu pratique comme nom
# d'utilisateur (long, minuscules hex seulement) ; `openssl rand -hex 16` donnerait
# exactement le même format. Pour un nom : genid ; un mot de passe : genpass.
alias genuser='openssl rand -base64 32 | md5sum | cut -d '\'' '\'' -f 1'

# =============================================================================
# Divers
# =============================================================================
alias chemins='print -rl -- $path'        # le PATH, un dossier par ligne
alias zconf='$EDITOR $ZCONF'              # ouvrir la config zsh
