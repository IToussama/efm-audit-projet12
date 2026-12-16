#!/usr/bin/env bash
# EFM Audit - Projet 12 : etat initial de la VM (lecture seule, sauf installation des outils).
# Usage : sudo bash 01-etat-initial.sh [--installer]
source "$(dirname "$0")/00-commun.sh"
exiger_root

if [ "${1:-}" = "--installer" ]; then
  apt update
  # --no-install-recommends : evite d'installer un serveur de messagerie recommande par AIDE
  apt install -y --no-install-recommends aide aide-common auditd lynis
fi

D=$(dossier_preuve "etat-initial-$(horodatage_utc)")
{
  echo '=== Systeme';        grep PRETTY_NAME /etc/os-release; uname -r
  hostnamectl | grep -E 'Static hostname|Operating System|Virtualization'
  echo '=== Identite';       id "${SUDO_USER:-root}"
  echo '=== Temps';          timedatectl
  timedatectl timesync-status 2>/dev/null | grep -E 'Server|Poll|Offset' || echo "timesync-status indisponible"
  echo '=== Disque';         df -h / /var /var/log
  echo '=== Paquets';        dpkg-query -W -f='${Package}\t${Version}\t${Status}\n' aide aide-common auditd lynis
  echo '=== auditd';         systemctl is-enabled auditd; systemctl is-active auditd; auditctl -s; auditctl -l
  echo '=== Ports en ecoute'; ss -tulpn
  echo '=== Pare-feu';       ufw status verbose; nft list ruleset
} 2>&1 | tee "$D/etat.txt"
figer "$D"
echo "Preuve : $D"
