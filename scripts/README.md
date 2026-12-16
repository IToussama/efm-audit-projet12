# Scripts

Ces scripts reprennent les commandes réellement exécutées pendant l'audit (12 au 15 décembre 2026). Ils servent à documenter la démarche et à la reproduire sur un **snapshot antérieur aux tests**.

| Script | Effet | Rôle |
|---|---|---|
| `00-commun.sh` | — | Fonctions communes : dossier de preuves `0700`, gel (`SHA256SUMS` + `0400`) |
| `01-etat-initial.sh` | Lecture (installation avec `--installer`) | État initial de la VM et des outils |
| `02-lynis-passage.sh <libellé>` | Lecture | Passage Lynis avec la commande fixe, archivé et figé |
| `03-lynis-comparer.sh <avant> <après>` | Lecture | Comparaison de deux passages |
| `10-test34-aide-reference.sh` | **Modifie** | Fichier de labo, configuration et référence AIDE dédiées |
| `11-test35-auditd-regle.sh installer\|verifier` | **Modifie** / lecture | Règle auditd persistante, vérification après redémarrage |
| `12-test34-35-modification.sh` | **Modifie** | Modification unique, détection AIDE et événement auditd |
| `20-couverture-auditd.sh installer\|tester` | **Modifie** / actions sans effet | Règles de couverture et test de chaque clé |
| `21-controle-compte-ordinaire.sh tester\|supprimer` | **Modifie** (compte de test) | Droits d'un compte sans privilège |
| `22-controle-journaux.sh` | Lecture | Horodatage, rotation, conservation, droits, planification AIDE |
| `23-constat-C1-groupe-adm.sh` | Lecture (sans sudo) | Lecture des journaux par le groupe `adm` |
| `30-correction-FIRE-4512.sh` | **Modifie** | UFW |
| `31-correction-FINT-4316.sh` | **Modifie** | Base AIDE système et contrôle quotidien |
| `32-correction-PKGS-7392.sh` | **Modifie** | Mises à jour de sécurité, nouvelle référence AIDE |
| `90-extraire-preuves-depot.sh` | Lecture | Extraction des éléments publiables vers ce dépôt |

Ordre suivi : `01` → `02 initial` → `30` → `10` → `11 installer` → redémarrage → `11 verifier` → `12` → `20` → `21 tester` → `22` → `31` → `02 apres-corrections` → `32` → `02 apres-mises-a-jour` → `21 supprimer` → `23` → `90`.

Tous les scripts, sauf `23`, se lancent avec `sudo` depuis le compte nominatif, afin que l'`auid` enregistré par auditd reste celui de la personne.
