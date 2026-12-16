# Extraits de preuves

Extraits relus des preuves brutes conservées sur la VM (`/var/local/efm-audit/preuves`), produits par `scripts/90-extraire-preuves-depot.sh`.

| Dossier | Contenu |
|---|---|
| `test34-aide/` | Version d'AIDE, état du fichier avant/après, initialisation, contrôles (codes 0 puis 4) |
| `test35-auditd/` | Règle chargée après redémarrage, horodatage du démarrage, événements auditd bruts et interprétés, `USER_CMD` |
| `test36-lynis/` | Contexte, synthèse et liste des écarts des 3 passages ; bilan initial → final |
| `test36-FIRE-4512/` | UFW avant/après, compteur, blocage du port 80 (MAC masquées) |
| `test36-FINT-4316/` | Base AIDE système : avant, initialisation, contrôle quotidien, premier rapport, empreintes |
| `test36-PKGS-7392/` | Mises à jour disponibles, versions installées, journal des modifications de `sudo` |
| `controles/` | Couverture auditd, compte ordinaire, journaux, groupe `adm` |

**Non publiés** (restent sur la VM) : rapports Lynis complets (`lynis-report.dat`, `lynis.log`), qui contiennent des identifiants de l'hôte et l'inventaire logiciel ; bases AIDE ; `audit.log`.

**Vérification** : `SHA256SUMS-brut` est la copie du fichier d'empreintes de la VM. Dans chaque dossier, `sha256sum -c --ignore-missing SHA256SUMS-brut` vérifie que les extraits copiés tels quels sont identiques aux preuves brutes. Les fichiers dont le nom contient `masque` ont été modifiés volontairement.
