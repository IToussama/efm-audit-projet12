#!/usr/bin/env bash
# EFM Audit - Projet 12 : comparaison de deux passages Lynis archives (lecture seule).
# Usage : sudo bash 03-lynis-comparer.sh <dossier_avant> <dossier_apres>
source "$(dirname "$0")/00-commun.sh"
exiger_root
A="${1:?dossier avant}"; B="${2:?dossier apres}"

ecarts() { grep -E '^(warning|suggestion)\[\]=' "$1/lynis-report.dat" | cut -d'|' -f1,2 | sort; }

for f in "$A" "$B"; do
  echo "== $(basename "$f")"
  grep -E '^(lynis_version|hardening_index|lynis_tests_done)=' "$f/lynis-report.dat"
done
echo "--- '<' = disparu, '>' = apparu"
diff <(ecarts "$A") <(ecarts "$B") | grep -E '^[<>]' || echo "(aucune difference)"
