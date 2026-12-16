#!/usr/bin/env bash
# EFM Audit - Projet 12 : correction FINT-4316 (aucune base AIDE systeme, controle quotidien en echec).
# MODIFIE LE SYSTEME. Deja execute le 15/12/2026 : ne pas relancer sur la VM auditee.
# Duree : environ 6 min pour l'initialisation, autant pour le controle.
# Retour arriere : sudo rm /var/lib/aide/aide.db /var/lib/aide/aide.db.new
source "$(dirname "$0")/00-commun.sh"
exiger_root
L=$(dossier_preuve test36-FINT-4316)

{ date -u; ls -la /var/lib/aide; grep -E '^database' /etc/aide/aide.conf; } > "$L/avant.txt" 2>&1

# Initialisation de la base systeme (outil fourni par aide-common)
aideinit -y -f 2>&1 | tail -n 15 | tee "$L/aideinit.txt"
ls -la /var/lib/aide | tee -a "$L/aideinit.txt"

# Execution immediate du controle planifie
systemctl start dailyaidecheck.service
{ systemctl status dailyaidecheck.service --no-pager | head -n 6
  journalctl -u dailyaidecheck.service --no-pager -n 8 -o short-iso
  ls -l /var/log/aide/
  head -n 15 /var/log/aide/aide.log
} 2>&1 | tee "$L/apres.txt" || true

install -m 0400 /var/log/aide/aide.log "$L/aide.log.premier-controle"
sha256sum /var/lib/aide/aide.db | tee "$L/empreinte-base-systeme.txt"
figer "$L"
