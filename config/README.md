# Configurations déployées

| Fichier du dépôt | Emplacement sur la VM | Rôle |
|---|---|---|
| `aide/aide-efm.conf` | `/etc/aide/aide-efm.conf` (`0600 root`) | Configuration AIDE dédiée au laboratoire (test 34) |
| `audit/rules.d/50-efm-demo.rules` | `/etc/audit/rules.d/` (`0640 root`) | Règle du test 35 |
| `audit/rules.d/51-efm-couverture.rules` | `/etc/audit/rules.d/` (`0640 root`) | Couverture : identité, privilèges, élévation, configurations, journaux d'audit, `loginuid-immutable` |
| `audit/auditd.conf` | `/etc/audit/auditd.conf` | Configuration du démon (conservation, saturation disque) — non modifiée |
| `efm-audit/demo.conf` | `/etc/efm-audit/demo.conf` (`0644 root`) | Fichier surveillé, **état final** (la 4ᵉ ligne est la modification du 14/12) |
| `ufw/ufw-status-verbose.txt` | — | État UFW après correction FIRE-4512 |

Ces fichiers sont extraits de la VM par `scripts/90-extraire-preuves-depot.sh` et remplacent ceux du modèle initial.

Configuration UFW appliquée (FIRE-4512) :

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.2.0/24 to any port 22 proto tcp comment 'SSH admin depuis le reseau du labo'
sudo ufw logging low
sudo ufw --force enable
```
