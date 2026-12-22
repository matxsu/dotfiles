# ~/.config/zsh/historique.zsh — historique des commandes.
# Fichier inchangé (~/.zsh_history, même format horodaté) : un retour arrière
# vers l'ancienne config retrouve tout. Pour le déplacer : variable ZSH_HISTFILE
# dans env.local.zsh (et déplacer le fichier à la main).

HISTFILE=${ZSH_HISTFILE:-$HOME/.zsh_history}
HISTSIZE=100000             # lignes gardées en mémoire (oh-my-zsh : 50 000)
SAVEHIST=100000             # lignes gardées sur disque (oh-my-zsh : 10 000)

# Commandes triviales non enregistrées (la ligne entière doit correspondre)
HISTORY_IGNORE='(ls|l|ll|la|lt|cd|cd ..|pwd|exit|clear|reload)'

setopt extended_history     # date et durée de chaque commande
setopt share_history        # panneaux tmux et fenêtres partagent l'historique en direct
setopt hist_fcntl_lock      # verrou système à l'écriture (sûr à plusieurs sessions)
setopt hist_expire_dups_first # quand il faut élaguer : les doublons partent d'abord
setopt hist_ignore_dups     # pas deux fois la même commande d'affilée
setopt hist_find_no_dups    # recherche : chaque commande n'apparaît qu'une fois
setopt hist_ignore_space    # une commande commençant par une ESPACE n'est pas gardée
                            # (pratique pour une commande contenant un secret)
setopt hist_reduce_blanks   # espaces superflus retirés
setopt hist_verify          # `!!`, `!$`… : la commande est montrée avant exécution
