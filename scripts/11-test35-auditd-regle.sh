#!/usr/bin/env bash
# EFM Audit - Projet 12 : test 35, regle auditd persistante sur le fichier de laboratoire.
# Usage : sudo bash 11-test35-auditd-regle.sh installer   (MODIFIE LE SYSTEME, deja execute le 14/12/2026)
#         sudo bash 11-test35-auditd-regle.sh verifier    (apres redemarrage, lecture seule)
source "$(dirname "$0")/00-commun.sh"
exiger_root
REGLE=/etc/audit/rules.d/50-efm-demo.rules

case "${1:-}" in
  installer)
    cat > "$REGLE" <<'EOF'
## EFM projet 12 - test 35 : surveillance du fichier de laboratoire
## w = ecriture, a = changement d'attributs (droits, proprietaire)
-w /etc/efm-audit/demo.conf -p wa -k efm_demo
EOF
    chmod 0640 "$REGLE"
    augenrules --check || true
    augenrules --load
    auditctl -l
    grep -n 'efm_demo' /etc/audit/audit.rules
    echo "Redemarrer la VM (sudo reboot), puis lancer : sudo bash $0 verifier"
    ;;
  verifier)
    A=$(dossier_preuve test35-auditd)
    U="${SUDO_USER:?lancer avec sudo depuis le compte nominatif}"
    # loginuid / sessionid de la session de l'utilisateur (processus parent de sudo)
    {
      date -u; uptime -s
      echo '--- regles chargees'; auditctl -l
      echo '--- ufw'; ufw status | head -n 3
      echo "--- session: loginuid=$(cat /proc/$PPID/loginuid) sessionid=$(cat /proc/$PPID/sessionid)"
    } 2>&1 | tee "$A/regle-chargee-apres-reboot.txt"
    install -m 0400 "$REGLE" "$A/"
    # Preuve de chargement au demarrage : CONFIG_CHANGE avec auid=unset
    ausearch -k efm_demo -m CONFIG_CHANGE -ts boot -i 2>/dev/null | tail -n 3 || true
    ;;
  *) echo "Usage : $0 installer|verifier" >&2; exit 1 ;;
esac
