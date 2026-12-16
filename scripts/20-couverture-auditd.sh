#!/usr/bin/env bash
# EFM Audit - Projet 12 : regles de couverture auditd et test fonctionnel de chaque cle.
# Usage : sudo bash 20-couverture-auditd.sh installer   (MODIFIE LE SYSTEME, deja execute le 14/12/2026)
#         sudo bash 20-couverture-auditd.sh tester      (actions sans effet sur le contenu des fichiers)
# Retour arriere : supprimer 51-efm-couverture.rules puis augenrules --load ;
#                  --loginuid-immutable ne se leve qu'au redemarrage.
source "$(dirname "$0")/00-commun.sh"
exiger_root
REGLES=/etc/audit/rules.d/51-efm-couverture.rules
DEPOT_REGLES="$(dirname "$0")/../config/audit/rules.d/51-efm-couverture.rules"

case "${1:-}" in
  installer)
    install -m 0640 -o root -g root "$DEPOT_REGLES" "$REGLES"
    augenrules --load >/dev/null
    auditctl -l
    auditctl -s | grep loginuid_immutable
    ;;
  tester)
    K=$(dossier_preuve controle-couverture-auditd)
    # Changement d'attribut sans effet : chmod vers le mode deja en place
    for f in /etc/sudoers /etc/ssh/sshd_config /etc/aide/aide.conf; do
      chmod "$(stat -c %a "$f")" "$f"
    done
    # Creation puis suppression immediate d'un temoin
    sh -c 'touch /var/lib/aide-efm/.temoin-efm && rm /var/lib/aide-efm/.temoin-efm'
    sh -c 'touch /var/log/audit/.temoin-efm && rm /var/log/audit/.temoin-efm'
    # Seuls les evenements SYSCALL portant la cle comptent (pas les chargements de regles)
    for k in privileges config_ssh config_aide base_aide journaux_audit; do
      n=$(ausearch -k "$k" -ts recent -i 2>/dev/null | grep -c "type=SYSCALL.*key=$k" || true)
      echo "$k : $n evenement(s) d'action"
      ausearch -k "$k" -ts recent -i 2>/dev/null | grep "type=SYSCALL.*key=$k" | head -n 1 \
        | grep -oE 'syscall=[a-z]+|success=[a-z]+|auid=[^ ]+|euid=[^ ]+|comm=[^ ]+' || true
    done 2>&1 | tee "$K/test-cles.txt"
    sha256sum /var/lib/aide-efm/aide.db   # la base de labo ne doit pas changer
    figer "$K"
    ;;
  *) echo "Usage : $0 installer|tester" >&2; exit 1 ;;
esac
