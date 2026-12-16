#!/usr/bin/env bash
# EFM Audit - Projet 12 : extraction des elements publiables vers le depot GitHub.
# Lecture seule sur les preuves brutes : copie une LISTE BLANCHE de fichiers, ne publie
# ni les rapports Lynis complets (identifiants de l'hote, inventaire), ni les bases AIDE,
# ni audit.log. Masque les adresses MAC.
# Usage (compte nominatif) : sudo bash 90-extraire-preuves-depot.sh
# Resultat : ~/efm-depot-export.tar.gz (proprietaire : le compte nominatif)
source "$(dirname "$0")/00-commun.sh"
exiger_root
U="${SUDO_USER:?lancer avec sudo depuis le compte nominatif}"
HOME_U=$(getent passwd "$U" | cut -d: -f6)
OUT="$HOME_U/efm-depot-export"
X="$OUT/preuves-extraits"
rm -rf "$OUT" "$HOME_U/efm-depot-export.tar.gz"
install -d -m 0700 "$OUT"

manquants=0
# cp_ext SOURCE DESTINATION : copie d'un fichier (relatif a $PREUVES ou absolu)
cp_ext() {
  local src="$1" dst="$2"
  case "$src" in /*) ;; *) src="$PREUVES/$src" ;; esac
  install -d "$(dirname "$dst")"
  if [ -f "$src" ]; then cp "$src" "$dst"; else echo "ABSENT : $src" >&2; manquants=$((manquants+1)); fi
}
# brut DOSSIER DEST : copie le SHA256SUMS de la VM pour verification des extraits non modifies
brut() { cp_ext "$1/SHA256SUMS" "$2/SHA256SUMS-brut"; }
un_seul() { ls -d "$PREUVES"/$1 2>/dev/null | head -n 1; }

# ---------- Test 34 ----------
for f in aide-version.txt demo-avant.txt aide-init.txt aide-check-initial.txt \
         aide-check-pre-modif.txt demo-apres.txt aide-check-apres-modif.txt; do
  cp_ext "test34-aide/$f" "$X/test34-aide/$f"
done
brut test34-aide "$X/test34-aide"

# ---------- Test 35 ----------
for f in regle-chargee-apres-reboot.txt horodatage-boot.txt heure-modification.txt \
         ausearch-brut.txt ausearch-interprete.txt sudo-user-cmd.txt; do
  cp_ext "test35-auditd/$f" "$X/test35-auditd/$f"
done
brut test35-auditd "$X/test35-auditd"

# ---------- Test 36 : Lynis (syntheses seulement) ----------
n=1
for motif in 'lynis-initial-*' 'lynis-apres-corrections-*' 'lynis-apres-mises-a-jour-*'; do
  d=$(un_seul "$motif")
  if [ -z "$d" ]; then echo "ABSENT : $motif" >&2; manquants=$((manquants+1)); n=$((n+1)); continue; fi
  nom="lynis-$n-$(basename "$d" | sed -E 's/^lynis-//; s/-[0-9]{8}T[0-9]{6}Z$//')"
  install -d "$X/test36-lynis"
  cp "$d/contexte.txt" "$X/test36-lynis/$nom-contexte.txt"
  sed -n '/Lynis security scan details/,/Lynis modules/p' "$d/lynis-console.txt" > "$X/test36-lynis/$nom-console-synthese.txt"
  {
    echo "# Extrait de $(basename "$d")/lynis-report.dat (identifiants d'hote et inventaire non publies)"
    grep -E '^(lynis_version|report_datetime_start|os_fullname|lynis_tests_done|hardening_index|vulnerable_package\[\])=' "$d/lynis-report.dat"
    echo "--- avertissements et suggestions (identifiant|libelle|detail)"
    grep -E '^(warning|suggestion)\[\]=' "$d/lynis-report.dat" | cut -d'|' -f1,2,3
  } > "$X/test36-lynis/$nom-ecarts.txt"
  cp "$d/SHA256SUMS" "$X/test36-lynis/$nom-SHA256SUMS-brut"
  n=$((n+1))
done
cp_ext synthese/lynis-bilan-initial-final.txt "$X/test36-lynis/lynis-bilan-initial-final.txt"

# ---------- Test 36 : FIRE-4512 ----------
for f in avant.txt apres.txt compteur-apres-test.txt; do
  cp_ext "test36-FIRE-4512/$f" "$X/test36-FIRE-4512/$f"
done
brut test36-FIRE-4512 "$X/test36-FIRE-4512"
if [ -f "$PREUVES/test36-FIRE-4512-complement/observations.txt" ]; then
  sed -E 's/MAC=[0-9a-fA-F:]+/MAC=<masque>/g' "$PREUVES/test36-FIRE-4512-complement/observations.txt" \
    > "$X/test36-FIRE-4512/blocage-port80-observations-masque.txt"
else
  echo "ABSENT : test36-FIRE-4512-complement/observations.txt" >&2; manquants=$((manquants+1))
fi

# ---------- Test 36 : FINT-4316 ----------
for f in avant.txt aideinit.txt apres.txt empreinte-base-systeme.txt aide.log.premier-controle; do
  cp_ext "test36-FINT-4316/$f" "$X/test36-FINT-4316/$f"
done
brut test36-FINT-4316 "$X/test36-FINT-4316"

# ---------- Test 36 : PKGS-7392 ----------
for f in avant-apt-upgradable.txt apres.txt changelog-sudo.txt controles-apres-maj.txt; do
  cp_ext "test36-PKGS-7392/$f" "$X/test36-PKGS-7392/$f"
done
brut test36-PKGS-7392 "$X/test36-PKGS-7392"

# ---------- Controles du sujet ----------
cp_ext controle-couverture-auditd/test-cles.txt "$X/controles/couverture-auditd/test-cles.txt"
brut controle-couverture-auditd "$X/controles/couverture-auditd"
for f in resultats.txt ausearch-tentative-refusee.txt aureport-cles.txt; do
  cp_ext "controle-compte-ordinaire/$f" "$X/controles/compte-ordinaire/$f"
done
brut controle-compte-ordinaire "$X/controles/compte-ordinaire"
for f in observations.txt compte-ordinaire-journaux.txt; do
  cp_ext "controle-journaux/$f" "$X/controles/journaux/$f"
done
brut controle-journaux "$X/controles/journaux"
if [ -d "$PREUVES/controle-groupe-adm" ]; then
  cp_ext controle-groupe-adm/resultats.txt "$X/controles/groupe-adm/resultats.txt"
  brut controle-groupe-adm "$X/controles/groupe-adm"
else
  echo "ABSENT : controle-groupe-adm (lancer d'abord : bash 23-constat-C1-groupe-adm.sh)" >&2; manquants=$((manquants+1))
fi

# ---------- Synthese d'integrite ----------
cp_ext synthese/empreintes-des-dossiers.txt "$X/empreintes-des-dossiers-15-12.txt"
( cd "$PREUVES" && sha256sum */SHA256SUMS ) > "$X/empreintes-des-dossiers-export.txt"
echo "fichiers non verrouilles : $(find "$PREUVES" -type f ! -perm 0400 | wc -l)" >> "$X/empreintes-des-dossiers-export.txt"

# ---------- Configurations deployees ----------
C="$OUT/config"
cp_ext /etc/aide/aide-efm.conf                       "$C/aide/aide-efm.conf"
cp_ext /etc/audit/rules.d/50-efm-demo.rules          "$C/audit/rules.d/50-efm-demo.rules"
cp_ext /etc/audit/rules.d/51-efm-couverture.rules    "$C/audit/rules.d/51-efm-couverture.rules"
cp_ext /etc/audit/auditd.conf                        "$C/audit/auditd.conf"
cp_ext /etc/efm-audit/demo.conf                      "$C/efm-audit/demo.conf"
install -d "$C/ufw"; ufw status verbose > "$C/ufw/ufw-status-verbose.txt"
auditctl -l > "$C/audit/regles-chargees.txt"

# ---------- Controle de publication ----------
echo "--- Recherche de motifs sensibles (doit etre vide) :"
grep -rniE 'password[[:space:]]*[=:]|secret|token|BEGIN [A-Z ]*PRIVATE KEY|hostid|MAC=[0-9a-f]{2}:' "$OUT" || echo "aucun motif sensible detecte"

( cd "$OUT" && find . -type f ! -name MANIFEST.sha256 -print0 | sort -z | xargs -0 sha256sum ) > "$OUT/MANIFEST.sha256"
chown -R "$U:$U" "$OUT"
tar -czf "$HOME_U/efm-depot-export.tar.gz" -C "$HOME_U" efm-depot-export
chown "$U:$U" "$HOME_U/efm-depot-export.tar.gz"; chmod 0600 "$HOME_U/efm-depot-export.tar.gz"
echo "Fichiers manquants : $manquants"
echo "$(find "$OUT" -type f | wc -l) fichiers -> $HOME_U/efm-depot-export.tar.gz"
