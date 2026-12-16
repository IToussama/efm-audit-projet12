#!/usr/bin/env bash
# EFM Audit - Projet 12 : un passage Lynis, toujours avec la meme commande, archive et fige.
# Usage : sudo bash 02-lynis-passage.sh <libelle>   (ex. initial, apres-corrections, apres-mises-a-jour)
# Lynis ecrase /var/log/lynis.log et /var/log/lynis-report.dat a chaque passage : on archive aussitot.
source "$(dirname "$0")/00-commun.sh"
exiger_root
LIBELLE="${1:?Usage : $0 <libelle>}"

TS=$(horodatage_utc)
D=$(dossier_preuve "lynis-$LIBELLE-$TS")
{
  echo "date_utc=$TS"; echo "operateur=${SUDO_USER:-root}"; echo "hote=$(hostname)"
  grep PRETTY_NAME /etc/os-release; uname -r
  echo "commande=lynis audit system --quick --no-colors"
  dpkg-query -W lynis aide aide-common auditd
} > "$D/contexte.txt"

lynis audit system --quick --no-colors 2>&1 | tee "$D/lynis-console.txt" \
  | sed -n '/Lynis security scan details/,/Lynis modules/p'

cp -p /var/log/lynis.log /var/log/lynis-report.dat "$D/"
figer "$D"
grep -E '^(lynis_version|hardening_index|lynis_tests_done)=' "$D/lynis-report.dat"
echo "Archive : $D"
