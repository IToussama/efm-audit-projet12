#!/usr/bin/env bash
# EFM Audit - Projet 12 : ce qu'un compte ordinaire peut lire ou modifier.
# Cree un compte sans privilege et SANS mot de passe (verrouille, aucune connexion possible).
# Usage : sudo bash 21-controle-compte-ordinaire.sh tester      (deja execute le 14/12/2026)
#         sudo bash 21-controle-compte-ordinaire.sh supprimer   (deja execute le 15/12/2026)
source "$(dirname "$0")/00-commun.sh"
exiger_root
CPT=efm-user

case "${1:-}" in
  tester)
    C=$(dossier_preuve controle-compte-ordinaire)
    id "$CPT" >/dev/null 2>&1 || useradd -m -s /bin/bash "$CPT"
    passwd -S "$CPT"
    sudo -u "$CPT" bash <<'EOF' 2>&1 | tee "$C/resultats.txt"
t(){ d="$1"; shift; if "$@" >/dev/null 2>&1; then echo "AUTORISE : $d"; else echo "REFUSE   : $d"; fi; }
echo "identite : $(id)"
t "ecrire dans demo.conf (tentative reelle)"   sh -c 'echo x >> /etc/efm-audit/demo.conf'
t "lire /var/log/audit/audit.log"              head -c1 /var/log/audit/audit.log
t "ecrire /var/log/audit/audit.log"            test -w /var/log/audit/audit.log
t "lister le dossier de preuves"               ls /var/local/efm-audit/preuves
t "lire la base AIDE du labo"                  cat /var/lib/aide-efm/aide.db
t "modifier la config AIDE du labo"            test -w /etc/aide/aide-efm.conf
t "lister /etc/audit/rules.d"                  ls /etc/audit/rules.d
t "consulter les regles auditd"                auditctl -l
t "lire /var/log/syslog"                       head -c1 /var/log/syslog
t "lire /var/log/auth.log"                     head -c1 /var/log/auth.log
t "utiliser sudo"                              sudo -n true
EOF
    # La tentative refusee doit etre tracee (success=no, uid=efm-user, auid=compte de connexion)
    ausearch -k efm_demo -sv no -ts today -i > "$C/ausearch-tentative-refusee.txt" 2>&1 || true
    aureport -k -ts today --summary > "$C/aureport-cles.txt" 2>&1 || true
    cat "$C/ausearch-tentative-refusee.txt" "$C/aureport-cles.txt"
    figer "$C"
    ;;
  supprimer)
    userdel -r "$CPT" 2>&1 || true
    id "$CPT" 2>&1 || true
    ausearch -k identite -ts recent -i 2>/dev/null | grep 'type=SYSCALL' | tail -n 1 \
      | grep -oE 'comm=[^ ]+|auid=[^ ]+|success=[^ ]+' || true
    ;;
  *) echo "Usage : $0 tester|supprimer" >&2; exit 1 ;;
esac
