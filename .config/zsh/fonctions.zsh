# ~/.config/zsh/fonctions.zsh — petites commandes maison, par catégorie.
# Chargé AVANT alias.zsh : ici `cp`, `rm`, `cat`… sont les commandes d'origine.
# Chaque fonction affiche son usage si on l'appelle mal. Liste : `functions | grep '()'`.

# =============================================================================
# Fichiers et dossiers
# =============================================================================

# mkcd <dossier> : crée le dossier (et ses parents) puis y entre.
mkcd() {
  [[ -n $1 ]] || { print -u2 "Usage : mkcd <dossier>"; return 1; }
  mkdir -p -- "$1" && builtin cd -- "$1"
}

# bak <fichier>… : copie de sauvegarde horodatée à côté de l'original,
# au format que tu utilises déjà : fichier.bak-AAAAMMJJhhmmss
bak() {
  (( $# )) || { print -u2 "Usage : bak <fichier>..."; return 1; }
  local f t=${(%):-%D{%Y%m%d%H%M%S}}
  for f in "$@"; do
    cp -a -- "$f" "$f.bak-$t" && print -r -- "copie : $f.bak-$t"
  done
}

# extract <archive>… : extrait n'importe quelle archive dans le dossier courant.
# extract -l <archive> : liste seulement le contenu.
# Archives (tar.*, zip, 7z, rar, iso, cpio…) : bsdtar (libarchive, déjà installé).
# Fichiers simplement compressés (.gz, .xz, .zst, .bz2) : l'original est gardé.
extract() {
  if [[ $1 == -l ]]; then shift; bsdtar -tvf "$@"; return; fi
  (( $# )) || { print -u2 "Usage : extract [-l] <archive>..."; return 1; }
  local f
  for f in "$@"; do
    [[ -f $f ]] || { print -u2 "Introuvable : $f"; continue; }
    case ${f:l} in
      *.tar|*.tar.*|*.tgz|*.tbz|*.tbz2|*.txz|*.tzst|*.zip|*.jar|*.7z|*.rar|*.iso|*.cpio|*.cab)
                bsdtar -xvf "$f" ;;
      *.gz)     gzip -dk -- "$f" ;;
      *.xz)     xz -dk -- "$f" ;;
      *.zst)    zstd -d -- "$f" ;;
      *.bz2)    bzip2 -dk -- "$f" ;;
      *)        bsdtar -xvf "$f" || print -u2 "Format non reconnu : $f" ;;
    esac
  done
}

# =============================================================================
# Paquets (pacman / yay / paru — choix : AUR_HELPER dans env.local.zsh)
# =============================================================================

# maj : mise à jour complète, dans l'ordre recommandé par le wiki Arch :
# actualités Arch d'abord, puis mise à jour, puis ce qui reste à traiter.
maj() {
  local aide=$AUR_HELPER
  (( $+commands[$aide] )) || aide=pacman
  if [[ $aide != pacman ]]; then
    print -P '%F{blue}== Actualités Arch récentes (à lire avant de mettre à jour)%f'
    $aide -Pw 2>/dev/null || print 'aucune'
  fi
  print -P '%F{blue}== Mise à jour%f'
  if [[ $aide == pacman ]]; then sudo pacman -Syu; else $aide -Syu; fi || return
  print -P '%F{blue}== Paquets orphelins (supprimer : purge-orphelins)%f'
  pacman -Qdtq || print 'aucun'
  if (( $+commands[pacdiff] )); then
    print -P '%F{blue}== Fichiers .pacnew/.pacsave à fusionner (sudo pacdiff)%f'
    pacdiff -o || true
  fi
}

# purge-orphelins : supprime les dépendances devenues inutiles (pacman demande confirmation).
purge-orphelins() {
  local -a orph=( ${(f)"$(pacman -Qdtq)"} )
  (( $#orph )) || { print 'Aucun paquet orphelin.'; return 0; }
  sudo pacman -Rns -- $orph
}

# nettoie-cache : garde les 2 dernières versions de chaque paquet installé,
# et aucune des paquets désinstallés (paccache, de pacman-contrib).
nettoie-cache() {
  sudo paccache -rk2 && sudo paccache -ruk0
}

# =============================================================================
# Réseau
# =============================================================================

# port <numéro> : qui écoute sur ce port ? (préfixer de sudo pour voir les
# processus des autres utilisateurs)
port() {
  [[ $1 == <-> ]] || { print -u2 "Usage : port <numéro>"; return 1; }
  ss -tulpn "( sport = :$1 )"
}

# monip : adresse IP publique (service : MONIP_URL)
monip() { curl -fsS --max-time 5 "$MONIP_URL"; print; }

# serveur-http [port=8000] [adresse=127.0.0.1] : partage le dossier courant.
# Par défaut visible de CE poste seulement ; `serveur-http 8000 0.0.0.0` l'ouvre au réseau.
serveur-http() {
  local port=${1:-8000} adresse=${2:-127.0.0.1}
  if [[ $adresse != (127.0.0.1|localhost|::1) ]]; then
    print -P "%F{yellow}Attention : $PWD est lisible depuis le réseau.%f"
  fi
  print "http://$adresse:$port/  (Ctrl-C pour arrêter)"
  python3 -m http.server "$port" --bind "$adresse"
}

# meteo [ville] : météo du jour et du lendemain (wttr.in). Sans ville : METEO_VILLE,
# sinon wttr.in devine la ville d'après l'adresse IP.
meteo() {
  local ville=${1:-$METEO_VILLE}
  curl -fsS --max-time 8 "https://wttr.in/${ville// /+}?2&F&lang=fr"
}

# =============================================================================
# Sécurité : générateurs, empreintes, chiffrement
# =============================================================================
# (l'alias genuser, gardé à l'identique, est dans alias.zsh)

# genpass [longueur=24] : mot de passe aléatoire (77 symboles, ~6,3 bits par
# caractère : 24 caractères ≈ 150 bits). Contient toujours minuscule, majuscule,
# chiffre et symbole. Pas d'espace, de guillemet, de $ ni de ` (collage sûr).
# Copier directement : genpass | wl-copy
genpass() {
  local n=${1:-24} mdp
  [[ $n == <-> ]] && (( n >= 8 )) || { print -u2 "Usage : genpass [longueur >= 8]"; return 1; }
  while :; do
    mdp=$(LC_ALL=C tr -dc 'A-Za-z0-9!#%+,./:=?@^_~-' </dev/urandom | head -c $n)
    [[ $mdp == *[a-z]* && $mdp == *[A-Z]* && $mdp == *[0-9]* && $mdp == *[^A-Za-z0-9]* ]] && break
  done
  print -r -- $mdp
}

# genphrase [mots=6] [séparateur=-] : phrase de passe facile à taper et à retenir.
# 6 mots de la liste EFF (7 776 mots) ≈ 77 bits. Utilise xkcdpass s'il est
# installé, sinon la liste GEN_LISTE_MOTS (voir a-lancer.sh).
genphrase() {
  local n=${1:-6} sep=${2:--}
  [[ $n == <-> ]] && (( n >= 4 )) || { print -u2 "Usage : genphrase [mots >= 4] [séparateur]"; return 1; }
  if (( $+commands[xkcdpass] )); then
    xkcdpass -n $n -d "$sep"
  elif [[ -r $GEN_LISTE_MOTS ]]; then
    awk '{print $NF}' "$GEN_LISTE_MOTS" | shuf -n $n --random-source=/dev/urandom | paste -sd "$sep"
  else
    print -u2 "Pas de liste de mots : installer xkcdpass, ou placer une liste dans $GEN_LISTE_MOTS"
    return 1
  fi
}

# genid [longueur=12] : identifiant aléatoire valable comme nom d'utilisateur presque
# partout (commence par une lettre, puis minuscules et chiffres) ; 12 → ~62 bits.
genid() {
  local n=${1:-12} debut reste
  [[ $n == <-> ]] && (( n >= 4 && n <= 32 )) || { print -u2 "Usage : genid [longueur 4 à 32]"; return 1; }
  debut=$(LC_ALL=C tr -dc 'a-z' </dev/urandom | head -c 1)
  reste=$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c $(( n - 1 )))
  print -r -- $debut$reste
}

# genuuid : identifiant unique standard (UUID v4), fourni par le noyau.
genuuid() { print -r -- "$(</proc/sys/kernel/random/uuid)"; }

# empreinte <fichier> [sha256 attendu] : affiche le SHA-256 ; avec une valeur
# attendue (page de téléchargement d'une ISO…), dit si c'est identique.
# (pas nommée `hash` : c'est une commande interne de zsh)
empreinte() {
  [[ -f $1 ]] || { print -u2 "Usage : empreinte <fichier> [sha256 attendu]"; return 1; }
  local h=${$(sha256sum -- "$1")[1]}
  if [[ -z $2 ]]; then
    print -r -- "$h  $1"
  elif [[ ${2:l} == $h ]]; then
    print -P '%F{green}IDENTIQUE%f'
  else
    print -P '%F{red}DIFFÉRENT%f'; print -r -- "  attendu : ${2:l}"; print -r -- "  obtenu  : $h"
    return 1
  fi
}

# chiffre <fichier> : chiffre avec une phrase de passe -> fichier.age (age) ou
# fichier.gpg (gpg, AES-256). L'original n'est PAS supprimé : à toi de le faire.
# Outil : CHIFFRE_OUTIL (vide = age s'il est installé, sinon gpg).
chiffre() {
  [[ -f $1 ]] || { print -u2 "Usage : chiffre <fichier>"; return 1; }
  local outil=$CHIFFRE_OUTIL
  [[ -n $outil ]] || { (( $+commands[age] )) && outil=age || outil=gpg; }
  local sortie=$1.$outil
  [[ -e $sortie ]] && { print -u2 "Existe déjà : $sortie"; return 1; }
  case $outil in
    age) age --passphrase --output "$sortie" "$1" ;;
    gpg) gpg --symmetric --cipher-algo AES256 --no-symkey-cache --output "$sortie" -- "$1" ;;
    *)   print -u2 "CHIFFRE_OUTIL inconnu : $outil (age ou gpg)"; return 1 ;;
  esac && print -r -- "chiffré : $sortie  (original conservé : $1)"
}

# dechiffre <fichier.age|fichier.gpg> : retrouve le fichier d'origine à côté.
dechiffre() {
  local sortie
  case $1 in
    *.age) sortie=${1%.age} ;;
    *.gpg) sortie=${1%.gpg} ;;
    *)     print -u2 "Usage : dechiffre <fichier.age|fichier.gpg>"; return 1 ;;
  esac
  [[ -f $1 ]] || { print -u2 "Introuvable : $1"; return 1; }
  [[ -e $sortie ]] && { print -u2 "Existe déjà : $sortie"; return 1; }
  case $1 in
    *.age) age --decrypt --output "$sortie" "$1" ;;
    *.gpg) gpg --decrypt --output "$sortie" -- "$1" ;;
  esac && print -r -- "déchiffré : $sortie"
}

# =============================================================================
# Docker
# =============================================================================

# dsh [conteneur] : shell dans un conteneur (bash s'il existe, sinon sh).
# Sans argument : choix du conteneur avec fzf.
dsh() {
  local c=$1
  [[ -n $c ]] || c=$(docker ps --format '{{.Names}}' | fzf --prompt='conteneur > ') || return 1
  [[ -n $c ]] || return 1
  docker exec -it "$c" sh -c 'command -v bash >/dev/null && exec bash || exec sh'
}

# =============================================================================
# Shell et serveurs
# =============================================================================

# reload : recharge la config zsh. `reload -c` vide d'abord les caches
# (complétions, init de starship/fzf/zoxide) : utile après une installation.
reload() {
  [[ $1 == -c ]] && rm -f -- $ZSH_CACHE_DIR/zcompdump-*(N) $ZSH_CACHE_DIR/init-*.zsh(N)
  exec zsh
}

# kit-serveur [options ssh] <utilisateur@hôte> : installe le kit bash + vim
# (KIT_SERVEUR_DIR) sur un serveur sans zsh. Une seule connexion ; les fichiers
# existants sont sauvegardés en ~/.bashrc.bak-AAAAMMJJhhmmss, etc.
# Exemple : kit-serveur -p 2222 admin@srv01
kit-serveur() {
  (( $# )) || { print -u2 "Usage : kit-serveur [options ssh] <utilisateur@hôte>"; return 1; }
  local f
  for f in bashrc bash_profile vimrc; do
    [[ -r $KIT_SERVEUR_DIR/$f ]] || { print -u2 "Manquant : $KIT_SERVEUR_DIR/$f"; return 1; }
  done
  tar -C "$KIT_SERVEUR_DIR" -cf - bashrc bash_profile vimrc | ssh "$@" '
    set -e
    d=$(date +%Y%m%d%H%M%S); t=$(mktemp -d)
    tar -xf - -C "$t"
    for f in bashrc bash_profile vimrc; do
      [ -f "$HOME/.$f" ] && cp -p "$HOME/.$f" "$HOME/.$f.bak-$d"
      cp "$t/$f" "$HOME/.$f"
    done
    rm -rf "$t"
    echo "Kit installé sur $(hostname). Anciens fichiers : ~/.*.bak-$d"'
}
