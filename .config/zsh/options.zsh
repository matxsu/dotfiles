# ~/.config/zsh/options.zsh — comportement général du shell (`man zshoptions`).
# Reprend ce qu'oh-my-zsh activait et dont tu te sers, rien de plus.

# --- Dossiers ----------------------------------------------------------------
setopt auto_cd              # taper un nom de dossier suffit pour y entrer (`..`, `~/src`)
setopt auto_pushd           # chaque cd empile le dossier : `cd -<Tab>` pour y revenir
setopt pushd_ignore_dups    # pas de doublons dans cette pile
setopt pushd_minus          # `cd -1` = dossier précédent (sens intuitif)

# --- Saisie ------------------------------------------------------------------
setopt interactive_comments # accepte les `# commentaires` tapés en ligne de commande
setopt no_beep              # silence
setopt no_flow_control      # Ctrl-S / Ctrl-Q ne gèlent plus le terminal
                            # (Ctrl-S retrouve son rôle officiel : recherche avant)
# Ctrl-W et Alt-Retour arrière s'arrêtent à toute ponctuation (/ . - _),
# comme sous oh-my-zsh : effacer un seul morceau de chemin.
WORDCHARS=''

# --- Tâches ------------------------------------------------------------------
setopt long_list_jobs       # `jobs` affiche aussi les PID
setopt notify               # fin d'une tâche de fond signalée tout de suite

# Volontairement NON activées (surprises fréquentes) :
#   extended_glob : `git reset HEAD^` deviendrait un motif et échouerait ;
#   no_clobber    : `>` refuserait d'écraser un fichier (il faudrait `>|`) ;
#   correct       : propositions de correction à chaque faute de frappe.
