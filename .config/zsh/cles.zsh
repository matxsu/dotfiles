# ~/.config/zsh/cles.zsh — clés SSH, GPG, age, mots de passe (takodana)
# Proposé par le chantier « clés » le 2026-12-02.
#
# Chargé par ~/.zshrc (zsh modulaire) : module « cles », après completion et
# touches, avant outils, fonctions et alias. Les noms ci-dessous ne recouvrent
# pas ceux de fonctions.zsh : le chiffrement par PHRASE DE PASSE y est déjà
# (chiffre / dechiffre), ainsi que genpass, genphrase, genid et empreinte.
# Ici : tout ce qui passe par des CLÉS (SSH, GPG, age).
#
# Mémo des commandes (tape `cles-aide`) :
#   cles                 vue d'ensemble : clés SSH, agent, clés GPG
#   cles-audit           contrôle : droits, phrases de passe, types, known_hosts...
#   cle-pub <usage>      affiche et copie une clé publique SSH (ex. cle-pub github)
#   cle-charge [-c] <usage> [durée]   charge une clé dans l'agent (défaut 4h)
#   cles-oublie          vide les agents SSH/GPG et ferme les connexions multiplexées
#   ssh-teste <hôte>     config effective + quelle clé est offerte/acceptée
#   ssh-empreinte <hôte> empreintes de la clé du serveur (à comparer AVANT d'accepter)
#   ssh-ferme [hôte]     ferme la connexion multiplexée (toutes sans argument)
#   ssh-oublie-hote <h>  retire un hôte de known_hosts (après réinstallation)
#   gpg-chiffre f [dest] chiffre par clé GPG (pour toi, et des destinataires)
#                        -> f.gpg ; se relit avec `dechiffre f.gpg` (fonctions.zsh)
#   age-chiffre / age-dechiffre      age par clés (identité ~/.config/age)
#   signe / verifie      signature GPG détachée (.asc) et vérification
#   ssh-signe / ssh-verifie          signature de fichier par clé SSH
#   commits-signes [n]   état des signatures des n derniers commits
#   gpg-expire [jours]   tes clés GPG qui expirent bientôt (défaut 60 j)
#   gpg-pub [id]         exporte et copie ta clé publique GPG
#   genuser              identifiant aléatoire (32 caractères hexadécimaux)
#   Ailleurs (fonctions.zsh) : chiffre/dechiffre (phrase de passe), genpass,
#   genphrase, genid, empreinte <fichier> [sha256].

# --- Variables -------------------------------------------------------------------

zmodload -F zsh/datetime p:EPOCHSECONDS 2>/dev/null   # pour gpg-expire

# gpg-agent doit savoir sur quel terminal afficher pinentry en mode texte.
# outils.zsh l'exporte aussi ; ici seulement si absent (module utilisable seul).
[[ -n ${GPG_TTY:-} ]] || export GPG_TTY=$TTY

# Agent SSH : normalement fourni par ~/.config/environment.d/50-ssh-agent.conf.
# Filet pour les shells qui n'en héritent pas (TTY, session ouverte avant le
# changement). On ne touche à rien s'il est déjà défini (agent transféré, etc.).
if [[ -z ${SSH_AUTH_SOCK:-} && -S ${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket ]]; then
  export SSH_AUTH_SOCK=${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket
fi

# age : identité (secrète, chiffrée par phrase de passe) et destinataires (publics).
typeset -g AGE_IDENTITE=${AGE_IDENTITE:-$HOME/.config/age/identite.age}
typeset -g AGE_DESTINATAIRES=${AGE_DESTINATAIRES:-$HOME/.config/age/destinataires.txt}

# pass (s'il est installé) : presse-papiers vidé après 20 s, mots de passe de 24.
if (( $+commands[pass] )); then
  export PASSWORD_STORE_CLIP_TIME=20
  export PASSWORD_STORE_GENERATED_LENGTH=24
fi

# --- Outils internes -------------------------------------------------------------

# Résout un nom d'usage en chemin de clé SSH : github -> ~/.ssh/id_ed25519_github
_cles_chemin() {
  local u=${1%.pub} c
  for c in "$u" ~/.ssh/id_ed25519_$u ~/.ssh/id_ed25519_sk_$u ~/.ssh/id_$u ~/.ssh/$u; do
    [[ -f $c.pub ]] && { print -r -- $c; return 0 }
  done
  print -u2 "Clé introuvable pour « $1 » (voir : cles)"
  return 1
}

_cles_copie() { # copie stdin dans le presse-papiers si possible
  if [[ -n ${WAYLAND_DISPLAY:-} ]] && (( $+commands[wl-copy] )); then
    wl-copy && print -u2 "(copié dans le presse-papiers)"
  else
    cat >/dev/null
  fi
}

# --- Vue d'ensemble et audit -------------------------------------------------------

cles() {
  local p
  print -P "%B== Clés SSH (~/.ssh) ==%b"
  for p in ~/.ssh/*.pub(N); do ssh-keygen -l -f $p; done
  for p in ~/.ssh/*(N.); do
    case ${p:t} in
      *.pub|config|known_hosts*|authorized_keys|allowed_signers|*.conf|*.old|*.bak*) ;;
      *) [[ -f $p.pub ]] || print "  ${p:t} : pas de .pub à côté (clé privée ?)" ;;
    esac
  done
  [[ -d ~/.ssh/archives ]] && print "  archives : $(print -l ~/.ssh/archives/*(N/) | wc -l) rotation(s) dans ~/.ssh/archives"
  print -P "\n%B== Agent SSH ==%b (${SSH_AUTH_SOCK:-aucun})"
  ssh-add -l 2>&1 | sed 's/^/  /'
  local cm=( ~/.ssh/cm/*(N=) )
  (( $#cm )) && print "  connexions multiplexées ouvertes : $#cm (ssh-ferme pour les fermer)"
  print -P "\n%B== GPG : tes clés secrètes ==%b  (sec# = clé primaire absente, c'est voulu)"
  gpg --list-secret-keys --keyid-format 0xlong 2>/dev/null | grep -E '^(sec|ssb|uid)' | sed 's/^/  /'
}

cles-audit() {
  local p k t b fp err ok=1
  print -P "%B== Droits ==%b"
  [[ $(stat -c %a ~/.ssh) == 700 ]] && print "  ~/.ssh : 700 OK" || { print "  ~/.ssh : $(stat -c %a ~/.ssh) -> chmod 700 ~/.ssh"; ok=0 }
  for p in ~/.ssh/*.pub(N); do
    k=${p%.pub}
    [[ -f $k ]] || continue
    [[ $(stat -c %a $k) == 600 ]] || { print "  ${k:t} : $(stat -c %a $k) -> chmod 600 $k"; ok=0 }
  done
  [[ -d ~/.gnupg ]] && { [[ $(stat -c %a ~/.gnupg) == 700 ]] || { print "  ~/.gnupg : -> chmod 700 ~/.gnupg"; ok=0 } }
  (( ok )) && print "  clés privées en 600 : OK"

  print -P "\n%B== Types et tailles (d'après les clés publiques) ==%b"
  for p in ~/.ssh/*.pub(N); do
    read -r b fp t <<<"$(ssh-keygen -l -f $p)"
    case $t in
      *'(ED25519)'|*'(ED25519-SK)') print "  ${p:t} : ed25519 OK" ;;
      *'(RSA)') (( b >= 3072 )) && print "  ${p:t} : RSA $b acceptable" || print "  ${p:t} : RSA $b trop court -> remplacer par ed25519" ;;
      *'(DSA)') print "  ${p:t} : DSA obsolète (refusé par OpenSSH 10) -> remplacer" ;;
      *) print "  ${p:t} : $t" ;;
    esac
  done

  print -P "\n%B== Phrases de passe ==%b"
  # Essai d'ouverture avec une phrase VIDE : la clé publique déduite part à la
  # poubelle, seul le message d'erreur éventuel est examiné. Rien n'est affiché.
  for p in ~/.ssh/*(N.); do
    case ${p:t} in *.pub|config|known_hosts*|authorized_keys|allowed_signers|*.conf|*.old|*.bak*) continue ;; esac
    if err=$(ssh-keygen -y -P '' -f $p 2>&1 >/dev/null); then
      print "  ${p:t} : SANS phrase de passe -> ssh-keygen -p -a 100 -f $p"
    elif [[ $err == *passphrase* ]]; then
      print "  ${p:t} : protégée par phrase de passe"
    fi
  done

  print -P "\n%B== known_hosts ==%b"
  if [[ -f ~/.ssh/known_hosts ]]; then
    local total hache
    total=$(grep -cvE '^(#|$)' ~/.ssh/known_hosts)
    hache=$(grep -c '^|1|' ~/.ssh/known_hosts)
    print "  $hache / $total entrées hachées"
    (( hache < total )) && print "  -> ssh-keygen -H -f ~/.ssh/known_hosts (puis supprimer known_hosts.old)"
  fi

  print -P "\n%B== Agent et transfert ==%b"
  [[ -n ${SSH_AUTH_SOCK:-} ]] && print "  agent : $SSH_AUTH_SOCK" || print "  agent : aucun (systemctl --user enable --now ssh-agent.socket)"
  [[ $(ssh -G audit.invalid 2>/dev/null | awk '/^forwardagent /{print $2}') == no ]] &&
    print "  ForwardAgent par défaut : no OK" || print "  ForwardAgent par défaut : ACTIVÉ -> à couper dans ~/.ssh/config"
  [[ $(ssh -G audit.invalid 2>/dev/null | awk '/^identitiesonly /{print $2}') == yes ]] &&
    print "  IdentitiesOnly par défaut : yes OK" || print "  IdentitiesOnly par défaut : no (toutes les clés sont offertes à tout serveur)"

  print -P "\n%B== Git ==%b"
  print "  format de signature : $(git config --get gpg.format || echo 'openpgp (défaut)')"
  print "  commits signés      : $(git config --get commit.gpgsign || echo non)"

  print -P "\n%B== GPG : expirations à 60 jours ==%b"
  gpg-expire 60
}

typeset -g _CLES_FICHIER=${${(%):-%x}:A}
cles-aide() { sed -n '/^# Mémo/,/^$/p' $_CLES_FICHIER | sed 's/^# \{0,1\}//' }

# --- SSH -------------------------------------------------------------------------

cle-pub() {
  (( $# )) || { print -u2 "usage : cle-pub <usage|chemin>   (ex. cle-pub github)"; return 1 }
  local c; c=$(_cles_chemin $1) || return 1
  cat $c.pub
  _cles_copie <$c.pub
}

cle-charge() {
  local -a opt=()
  [[ $1 == -c ]] && { opt=(-c); shift }   # -c : confirmation à chaque usage
  (( $# )) || { print -u2 "usage : cle-charge [-c] <usage> [durée, défaut 4h]"; return 1 }
  local c; c=$(_cles_chemin $1) || return 1
  ssh-add $opt -t ${2:-4h} $c
}

cles-oublie() {
  if [[ -x ~/.local/bin/cles-oublie ]]; then
    ~/.local/bin/cles-oublie "$@"
  else
    ssh-add -D; gpgconf --reload gpg-agent
  fi
}

ssh-teste() {
  (( $# )) || { print -u2 "usage : ssh-teste <hôte> [options ssh]"; return 1 }
  local h=$1; shift
  print -P "%BConfiguration effective%b (ssh -G $h) :"
  ssh -G $h "$@" | grep -E '^(hostname|user|port|identityfile|identitiesonly|proxyjump|hostkeyalias|userknownhostsfile) ' | sed 's/^/  /'
  print -P "\n%BConnexion de test%b (nouvelle connexion, sans multiplexage, 8 s max) :"
  ssh -v -T -o ConnectTimeout=8 -o ControlMaster=no -o ControlPath=none $h "$@" true 2>&1 |
    grep -E 'Authenticated to|Server accepts key|Offering public key|Authentications that can continue|Permission denied|Host key verification failed|Connection (refused|timed out)|successfully authenticated|Could not resolve' |
    sed -e 's/^debug1: /  /' -e 's/^/  /'
}

ssh-empreinte() {
  (( $# )) || { print -u2 "usage : ssh-empreinte <hôte>"; return 1 }
  local hn port
  hn=$(ssh -G $1 | awk '/^hostname /{print $2}')
  port=$(ssh -G $1 | awk '/^port /{print $2}')
  print "Clés présentées par $hn:$port (à comparer avec celles affichées SUR le serveur :"
  print " for f in /etc/ssh/ssh_host_*_key.pub; do ssh-keygen -l -f \$f; done)"
  ssh-keyscan -T 5 -p $port $hn 2>/dev/null | ssh-keygen -l -f - | sed 's/^/  /'
}

ssh-ferme() {
  if (( $# )); then
    ssh -O exit $1
  else
    local s n=0
    for s in ~/.ssh/cm/*(N=); do ssh -o ControlPath=$s -O exit ssh-ferme 2>/dev/null && (( n++ )); done
    print "$n connexion(s) multiplexée(s) fermée(s)."
  fi
}

ssh-oublie-hote() {
  (( $# )) || { print -u2 "usage : ssh-oublie-hote <hôte|ip|[ip]:port>"; return 1 }
  ssh-keygen -R $1
}

# --- GPG -------------------------------------------------------------------------

gpg-chiffre() { # gpg-chiffre <fichier> [destinataire...]  -> <fichier>.gpg
  (( $# )) || { print -u2 "usage : gpg-chiffre <fichier> [destinataire...]  (sans destinataire : pour toi)"; return 1 }
  local f=$1 r moi; shift
  [[ -f $f ]] || { print -u2 "introuvable : $f"; return 1 }
  [[ -e $f.gpg ]] && { print -u2 "existe déjà : $f.gpg"; return 1 }
  local -a args=()
  for r in "$@"; do args+=(--recipient $r); done
  if (( ! $#args )); then
    args=(--default-recipient-self)
  else
    # Toujours s'ajouter soi-même, pour pouvoir relire ce qu'on a envoyé.
    moi=$(gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^fpr:/{print $10; exit}')
    [[ -n $moi ]] && args+=(--encrypt-to $moi)
  fi
  gpg --encrypt $args --output $f.gpg -- $f && print "-> $f.gpg (relire : dechiffre $f.gpg ; l'original est intact)"
}

signe() { # signature détachée en clair : <fichier>.asc
  (( $# )) || { print -u2 "usage : signe <fichier>"; return 1 }
  gpg --armor --detach-sign --output $1.asc -- $1 && print "-> $1.asc"
}

verifie() { # verifie <fichier> [signature]  (cherche .asc puis .sig)
  (( $# )) || { print -u2 "usage : verifie <fichier> [signature]"; return 1 }
  local sig=${2:-}
  [[ -z $sig && -f $1.asc ]] && sig=$1.asc
  [[ -z $sig && -f $1.sig ]] && sig=$1.sig
  [[ -n $sig ]] || { print -u2 "signature introuvable ($1.asc / $1.sig)"; return 1 }
  gpg --verify -- $sig $1
}

gpg-expire() { # tes clés et sous-clés qui expirent dans moins de N jours
  local jours=${1:-60}
  gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: -v now=$EPOCHSECONDS -v lim=$(( jours * 86400 )) '
    $1=="sec" || $1=="ssb" {
      if ($7 == "") next
      r = $7 - now
      if (r < 0) etat = "EXPIRÉE"; else if (r < lim) etat = "expire dans " int(r/86400) " j"; else next
      printf "  %s %s [%s] %s\n", $1, $5, $12, etat; n++
    }
    END { if (!n) print "  rien à signaler" }'
}

gpg-pub() { # gpg-pub [identifiant] : clé publique en ASCII, copiée
  local id=${1:-$(gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^fpr:/{print $10; exit}')}
  [[ -n $id ]] || { print -u2 "aucune clé GPG secrète"; return 1 }
  gpg --armor --export $id | tee >(_cles_copie)
}

# --- age (chiffrement simple, moderne) ---------------------------------------------

age-chiffre() { # age-chiffre <fichier> [destinataire|fichier .pub...]
  (( $+commands[age] )) || { print -u2 "age absent : sudo pacman -S age"; return 1 }
  (( $# )) || { print -u2 "usage : age-chiffre <fichier> [age1...|ssh-ed25519 ...|fichier.pub]"; return 1 }
  local f=$1 r; shift
  [[ -e $f.age ]] && { print -u2 "existe déjà : $f.age"; return 1 }
  local -a args=()
  [[ -f $AGE_DESTINATAIRES ]] && args+=(-R $AGE_DESTINATAIRES)
  for r in "$@"; do
    if [[ -f $r ]]; then args+=(-R $r); else args+=(-r $r); fi
  done
  (( $#args )) || { print -u2 "aucun destinataire (créer $AGE_DESTINATAIRES, voir rapport)"; return 1 }
  age $args -o $f.age -- $f && print "-> $f.age"
}

age-dechiffre() { # age-dechiffre <fichier.age> [identité]  (identité : fichier age ou clé SSH privée)
  (( $+commands[age] )) || { print -u2 "age absent : sudo pacman -S age"; return 1 }
  (( $# )) || { print -u2 "usage : age-dechiffre <fichier.age> [identité]"; return 1 }
  local f=$1 sortie=${1%.age} id=${2:-$AGE_IDENTITE}
  [[ $sortie == $f ]] && sortie=$f.clair
  [[ -e $sortie ]] && { print -u2 "existe déjà : $sortie"; return 1 }
  age -d -i $id -o $sortie -- $f && print "-> $sortie"
}

# --- Signatures SSH de fichiers et de commits ---------------------------------------

ssh-signe() { # ssh-signe <fichier> [usage, défaut signature-git]  -> <fichier>.sig
  (( $# )) || { print -u2 "usage : ssh-signe <fichier> [usage]"; return 1 }
  local c; c=$(_cles_chemin ${2:-signature-git}) || return 1
  ssh-keygen -Y sign -f $c.pub -n file -- $1
}

ssh-verifie() { # ssh-verifie <fichier> <identité (courriel)>  (via ~/.ssh/allowed_signers)
  (( $# == 2 )) || { print -u2 "usage : ssh-verifie <fichier> <courriel>"; return 1 }
  ssh-keygen -Y verify -f ~/.ssh/allowed_signers -I $2 -n file -s $1.sig <$1
}

commits-signes() { # état des signatures des n derniers commits
  git log -n ${1:-10} --format='%G? %<(20,trunc)%GS %h %s' || return
  print "  G = bonne  U = bonne, signataire non approuvé  B = mauvaise  N = aucune  E = invérifiable"
}

# --- Générateurs -----------------------------------------------------------------

# Alias de Mathis, gardé tel quel : 32 caractères hexadécimaux aléatoires
# (aléa d'openssl, passé dans md5 : pratique pour un identifiant, pas un mot de passe).
# Également défini, à l'identique, dans alias.zsh (chargé après) : sans conséquence.
alias genuser='openssl rand -base64 32 | md5sum | cut -d '\'' '\'' -f 1'

# --- Alias courts ------------------------------------------------------------------
alias cles-agent='ssh-add -l'                          # clés chargées dans l'agent
alias gpg-cles='gpg --list-secret-keys --keyid-format 0xlong'
alias gpg-recharge='gpg-connect-agent reloadagent /bye' # relit gpg-agent.conf, vide le cache

# --- Complétion ---------------------------------------------------------------------
if (( $+functions[compdef] )); then
  _cles_usages() {
    local -a u
    u=( ~/.ssh/*.pub(N:t:r) )
    u=( ${u#id_ed25519_sk_} ); u=( ${u#id_ed25519_} )
    compadd -a u
  }
  compdef _cles_usages cle-pub cle-charge
  compdef _ssh_hosts ssh-teste ssh-empreinte ssh-ferme ssh-oublie-hote 2>/dev/null
fi
