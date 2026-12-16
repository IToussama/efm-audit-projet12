#!/usr/bin/env bash
# EFM Audit - Projet 12 : correction PKGS-7392 (paquet vulnerable : sudo).
# MODIFIE LE SYSTEME. Deja execute le 15/12/2026 : ne pas relancer sur la VM auditee.
# Prealable (VMware) : snapshot "02-avant-mises-a-jour" = moyen de retour arriere.
# Mises a jour au sein d'Ubuntu 24.04 uniquement, configurations locales conservees.
source "$(dirname "$0")/00-commun.sh"
exiger_root
U=$(dossier_preuve test36-PKGS-7392)

apt list --upgradable 2>/dev/null > "$U/avant-apt-upgradable.txt"
apt-get update
NEEDRESTART_MODE=a DEBIAN_FRONTEND=noninteractive apt-get upgrade -y \
  -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold

{ dpkg-query -W sudo tmux; echo '--- dpkg.log'; grep -E ' upgrade (sudo|tmux):' /var/log/dpkg.log | tail -n 2; } \
  | tee "$U/apres.txt"
apt changelog sudo 2>/dev/null | head -n 15 | tee "$U/changelog-sudo.txt" || true
[ -f /var/run/reboot-required ] && echo "REDEMARRAGE REQUIS" || echo "pas de redemarrage requis"

# Les controles deja en place doivent etre intacts
{ ufw status | head -n 1; echo "regles auditd : $(auditctl -l | wc -l)"; auditctl -s | grep loginuid_immutable; } \
  | tee "$U/controles-apres-maj.txt"

# Changement autorise -> nouvelle reference AIDE systeme
aideinit -y -f 2>&1 | tail -n 3
echo "apres mise a jour : $(sha256sum /var/lib/aide/aide.db)"
figer "$U"
echo "Ensuite : sudo bash 02-lynis-passage.sh apres-mises-a-jour"
