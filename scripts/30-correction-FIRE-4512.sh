#!/usr/bin/env bash
# EFM Audit - Projet 12 : correction FIRE-4512 (aucun filtrage reseau).
# MODIFIE LE SYSTEME. Deja execute le 13/12/2026 : ne pas relancer sur la VM auditee.
# Usage : sudo IFACE=ens33 bash 30-correction-FIRE-4512.sh
# Retour arriere : sudo ufw disable ; puis sudo ufw --force reset (anciennes regles sauvegardees dans /etc/ufw/*.rules.<date>)
# En cas de perte d'acces SSH : console VMware, puis sudo ufw disable.
source "$(dirname "$0")/00-commun.sh"
exiger_root
IFACE="${IFACE:-ens33}"
P=$(dossier_preuve test36-FIRE-4512)

{ date -u; ufw status verbose; echo '--- nft'; nft list ruleset; } > "$P/avant.txt" 2>&1

# Sous-reseau connecte, determine par le noyau
NET=$(ip -o -4 route show dev "$IFACE" scope link | awk '{print $1}' | head -n1)
[ -n "$NET" ] || { echo "Sous-reseau de $IFACE introuvable : arret." >&2; exit 1; }
echo "NET=$NET"

# La regle SSH est ajoutee AVANT l'activation pour ne pas couper la session
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$NET" to any port 22 proto tcp comment 'SSH admin depuis le reseau du labo'
ufw logging low
ufw --force enable

{ date -u; ufw status verbose
  echo '--- service'; systemctl is-enabled ufw; grep '^ENABLED' /etc/ufw/ufw.conf
  echo '--- nft (extrait)'; nft list ruleset | grep -E 'chain ufw-user-input|dport 22'
} 2>&1 | tee "$P/apres.txt"

echo "Tests depuis PowerShell (Windows) :"
echo "  Test-NetConnection <IP_VM> -Port 22   -> attendu TcpTestSucceeded : True"
echo "  Test-NetConnection <IP_VM> -Port 80   -> attendu TcpTestSucceeded : False + ligne [UFW BLOCK]"
