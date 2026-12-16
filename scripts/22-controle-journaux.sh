#!/usr/bin/env bash
# EFM Audit - Projet 12 : horodatage, rotation, conservation et droits des journaux ;
# planification du controle AIDE. Lecture seule (les tests du compte ordinaire sont des tests de droits).
# Prerequis : le compte efm-user existe (script 21). Deja execute le 14/12/2026.
# Usage : sudo bash 22-controle-journaux.sh
source "$(dirname "$0")/00-commun.sh"
exiger_root
J=$(dossier_preuve controle-journaux)

{
echo '=== 1. auditd.conf (complet, sans commentaires)'
grep -vE '^\s*(#|$)' /etc/audit/auditd.conf
echo; echo '=== 2. journald : persistance, retention, taille'
systemd-analyze cat-config systemd/journald.conf | grep -vE '^\s*(#|$)'
ls -ld /var/log/journal; journalctl --disk-usage
echo; echo '=== 3. rsyslog + format horodatage'
systemctl is-active rsyslog
ls -l /var/log/syslog /var/log/auth.log /var/log/kern.log /var/log/ufw.log
tail -n 1 /var/log/auth.log
echo; echo '=== 4. logrotate'
grep -vE '^\s*(#|$)' /etc/logrotate.conf
cat /etc/logrotate.d/rsyslog
systemctl list-timers logrotate.timer --no-pager
echo; echo '=== 5. AIDE : planification et base systeme'
systemctl list-timers --all --no-pager | grep -i aide
systemctl cat dailyaidecheck.timer | grep -vE '^\s*(#|$)'
ls -l /etc/cron.daily/aide
grep -vE '^\s*(#|$)' /etc/default/aide
ls -la /var/lib/aide
journalctl -u dailyaidecheck.service --no-pager -n 10
} 2>&1 | tee "$J/observations.txt" || true

id efm-user >/dev/null 2>&1 || { echo "efm-user absent : lancer d'abord 21-controle-compte-ordinaire.sh tester" >&2; exit 1; }
sudo -u efm-user bash -c '
t(){ d="$1"; shift; if "$@" >/dev/null 2>&1; then echo "AUTORISE : $d"; else echo "REFUSE   : $d"; fi; }
t "ecrire /var/log/syslog"                 test -w /var/log/syslog
t "creer/supprimer dans /var/log"          test -w /var/log
t "creer/supprimer dans /var/log/audit"    test -w /var/log/audit
t "lire le journal systeme journald"       test -r "$(ls -d /var/log/journal/*/ 2>/dev/null | head -n1)system.journal"
t "ecrire /var/lib/aide (base systeme)"    test -w /var/lib/aide
' 2>&1 | tee "$J/compte-ordinaire-journaux.txt"
figer "$J"
