#!/usr/bin/env bash
# EFM Audit - Projet 12 : LA modification unique, puis exploitation AIDE (test 34) et auditd (test 35).
# MODIFIE LE SYSTEME. Deja execute le 14/12/2026 a 14:48:44 UTC : ne pas relancer sur la VM auditee.
# A lancer depuis la session nominative : sudo bash 12-test34-35-modification.sh
#   -> tee s'execute en root (euid=0) mais l'auid reste celui du compte de connexion.
source "$(dirname "$0")/00-commun.sh"
exiger_root
F=/etc/efm-audit/demo.conf

if grep -qx 'mode=maintenance' "$F"; then
  echo "Refus : la modification a deja ete effectuee (une seule modification pour les tests 34 et 35)." >&2
  exit 1
fi
auditctl -l | grep -q 'efm_demo' || { echo "Refus : la regle efm_demo n'est pas chargee." >&2; exit 1; }

T=$(dossier_preuve test34-aide)
A=$(dossier_preuve test35-auditd)

# --- LA modification (ajout sur place : meme inode) ---
date -u +'%F %T' | tee "$A/heure-modification.txt"
echo 'mode=maintenance' | tee -a "$F"
stat -c '%n %A %U:%G taille=%s inode=%i mtime=%y ctime=%z' "$F" | tee "$T/demo-apres.txt"

# --- Test 34 : detection AIDE ; code attendu 4 (entrees modifiees) ---
set +e
aide --config=/etc/aide/aide-efm.conf --check 2>&1 | tee "$T/aide-check-apres-modif.txt"; rc=${PIPESTATUS[0]}
set -e
echo "check code=$rc" | tee -a "$T/aide-check-apres-modif.txt"
# La reference ne doit pas avoir change
( cd "$T" && sha256sum aide.db.reference-initiale /var/lib/aide-efm/aide.db )

# --- Test 35 : evenement auditd, brut puis interprete ---
ausearch -k efm_demo -m SYSCALL -ts today    2>&1 | tee "$A/ausearch-brut.txt"
ausearch -k efm_demo -m SYSCALL -ts today -i 2>&1 | tee "$A/ausearch-interprete.txt"
ausearch -m USER_CMD -ts today -i 2>&1 | grep -B1 -A1 'demo.conf' | tee "$A/sudo-user-cmd.txt" || true

figer "$T"; figer "$A"
