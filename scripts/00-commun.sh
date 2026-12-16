#!/usr/bin/env bash
# EFM Audit - Projet 12 : fonctions communes, chargees par les autres scripts.
set -euo pipefail

PREUVES=/var/local/efm-audit/preuves

exiger_root() {
  [ "$(id -u)" -eq 0 ] || { echo "Erreur : lancer ce script avec sudo depuis le compte nominatif." >&2; exit 1; }
}

horodatage_utc() { date -u +%Y%m%dT%H%M%SZ; }

# dossier_preuve NOM : cree $PREUVES/NOM en 0700 root et affiche son chemin
dossier_preuve() {
  install -d -m 0700 -o root -g root "$PREUVES/$1"
  echo "$PREUVES/$1"
}

# figer DOSSIER : empreintes SHA-256 de tous les fichiers + lecture seule (0400)
figer() {
  local d="$1"
  [ -f "$d/SHA256SUMS" ] && chmod u+w "$d/SHA256SUMS"
  ( cd "$d" \
    && find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' | sort | xargs -r sha256sum > SHA256SUMS \
    && chmod 0400 ./* )
}
