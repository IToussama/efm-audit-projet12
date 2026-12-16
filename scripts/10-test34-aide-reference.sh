#!/usr/bin/env bash
# EFM Audit - Projet 12 : test 34, preparation de la reference AIDE de laboratoire.
# MODIFIE LE SYSTEME. Deja execute le 13/12/2026 : ne pas relancer sur la VM auditee.
# Usage : sudo bash 10-test34-aide-reference.sh
source "$(dirname "$0")/00-commun.sh"
exiger_root
CONF=/etc/aide/aide-efm.conf
BASE=/var/lib/aide-efm/aide.db

if [ -e "$BASE" ]; then
  echo "Refus : $BASE existe deja (reference a preserver jusqu'a la fin de la comparaison)." >&2
  exit 1
fi

T=$(dossier_preuve test34-aide)
aide --version > "$T/aide-version.txt" 2>&1

# 1) Fichier de laboratoire cree AVANT la reference
install -d -m 0755 -o root -g root /etc/efm-audit
printf '%s\n' '# Fichier de configuration de laboratoire - EFM projet 12' 'service=demo' 'niveau_log=info' \
  > /etc/efm-audit/demo.conf
chmod 0644 /etc/efm-audit/demo.conf
stat -c '%n %A %U:%G taille=%s inode=%i mtime=%y' /etc/efm-audit/demo.conf | tee "$T/demo-avant.txt"

# 2) Configuration dediee, base distincte de /var/lib/aide (lisible par root seul)
install -d -m 0700 -o root -g root /var/lib/aide-efm
cat > "$CONF" <<'EOF'
# AIDE - configuration dediee au laboratoire EFM (projet 12)
# Base distincte de la base systeme /var/lib/aide/aide.db
database_in=file:/var/lib/aide-efm/aide.db
database_out=file:/var/lib/aide-efm/aide.db.new
gzip_dbout=no
report_url=stdout

# Permissions, inode, liens, proprietaire, groupe, taille, mtime, ctime, empreinte SHA-512
EFM = p+i+n+u+g+s+m+c+sha512

/etc/efm-audit EFM
EOF
chmod 0600 "$CONF"

# 3) Verification de la configuration
aide --config="$CONF" --config-check && echo "config-check code=0"

# 4) Initialisation puis activation de la reference
aide --config="$CONF" --init 2>&1 | tee "$T/aide-init.txt"
mv /var/lib/aide-efm/aide.db.new "$BASE"
chmod 0600 "$BASE"

# 5) Copie figee de la reference initiale
install -m 0400 "$BASE" "$T/aide.db.reference-initiale"
( cd "$T" && sha256sum aide.db.reference-initiale "$BASE" )

# 6) Controle initial : attendu "NO differences", code 0
set +e
aide --config="$CONF" --check 2>&1 | tee "$T/aide-check-initial.txt"; rc=${PIPESTATUS[0]}
set -e
echo "check code=$rc"
