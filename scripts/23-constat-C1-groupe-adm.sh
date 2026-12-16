#!/usr/bin/env bash
# EFM Audit - Projet 12 : constat C1, lecture des journaux par le groupe adm SANS sudo.
# Lecture seule. A lancer SANS sudo depuis le compte nominatif (membre de adm) :
#   bash 23-constat-C1-groupe-adm.sh
# Le resultat est ensuite archive (sudo demande) dans le dossier de preuves.
set -euo pipefail
PREUVES=/var/local/efm-audit/preuves
[ "$(id -u)" -ne 0 ] || { echo "A lancer SANS sudo : le test porte sur les droits du compte." >&2; exit 1; }

oui_non() { if "$@" >/dev/null 2>&1; then echo "OUI"; else echo "NON"; fi; }
OUT=$(mktemp)
{
  echo "date_utc=$(date -u +'%F %T')"
  echo "identite : $(id)"
  ls -ld /var/log/audit /var/log/journal /var/log/aide 2>&1 || true
  ls -l /var/log/audit/audit.log /var/log/syslog /var/log/auth.log /var/log/aide/aide.log 2>&1 || true
  echo "LECTURE audit.log sans sudo        : $(oui_non head -c1 /var/log/audit/audit.log)"
  echo "LECTURE auth.log sans sudo         : $(oui_non head -c1 /var/log/auth.log)"
  echo "LECTURE syslog sans sudo           : $(oui_non head -c1 /var/log/syslog)"
  echo "LECTURE aide.log sans sudo         : $(oui_non head -c1 /var/log/aide/aide.log)"
  echo "LECTURE journald (ssh) sans sudo   : $(oui_non sh -c 'journalctl -q -u ssh -n 1 --no-pager | grep -q .')"
  echo "ECRITURE audit.log sans sudo       : $(oui_non test -w /var/log/audit/audit.log)"
  echo "ECRITURE auth.log sans sudo        : $(oui_non test -w /var/log/auth.log)"
} | tee "$OUT"

D="$PREUVES/controle-groupe-adm"
sudo install -d -m 0700 -o root -g root "$D"
sudo install -m 0400 -o root -g root "$OUT" "$D/resultats.txt"
sudo sh -c "cd '$D' && sha256sum resultats.txt > SHA256SUMS && chmod 0400 SHA256SUMS && ls -l"
rm -f "$OUT"
