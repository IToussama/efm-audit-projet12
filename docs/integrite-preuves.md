# Intégrité des preuves

## Principe

- Les preuves brutes sont conservées sur la VM auditée, dans `/var/local/efm-audit/preuves` : répertoire `0700 root`, fichiers en `0400`.
- Chaque dossier contient un fichier `SHA256SUMS` (empreintes SHA-256 de ses fichiers).
- L'empreinte de chaque `SHA256SUMS` a été calculée le 15/12/2026 et **copiée hors de la VM** (poste Windows, puis ce dépôt).
- Contrôle final : `fichiers non verrouilles : 0`.

Toute modification ultérieure d'une preuve brute change l'empreinte de son dossier. La base AIDE système surveille en outre `/var/local/efm-audit/preuves` (le contrôle du 15/12 a détecté un ajout dans `test36-FINT-4316/aideinit.txt`, effectué après l'initialisation).

## Empreintes des dossiers (15/12/2026)

```
dc2f219c2b428d147dceb0635ec8ba71298b9693c3907c791871e7b381d90aaf  controle-compte-ordinaire/SHA256SUMS
67c9902ebc7f35105b90c2fefe2df32fd9a1d3126a12a95ccec36861c1b7df24  controle-couverture-auditd/SHA256SUMS
dccb67d34c4f3a098b0285caec6fdfd64c1fc41ba85a6c0d106aab8cdf6d91b2  controle-journaux/SHA256SUMS
6419ba0a0079f6f1da76134e1820db0aa696b8c5d0e230cc6e88a7778e2646e3  lynis-apres-corrections-20261215T123702Z/SHA256SUMS
0896fb39fb942bdc3d220907b682dac3059ce20a872ab833d6f3f99d1c343d3f  lynis-apres-mises-a-jour-20261215T161043Z/SHA256SUMS
67ea2d5c8768e461a5e908e6fdc4bfbcc014be8340d4ef023c97dccbd1616dec  lynis-initial-20261212T184354Z/SHA256SUMS
beaf891b092e5802ece7c14668f0bde4898fd21cb33d036c8f11c19da27a14fa  synthese/SHA256SUMS
c5e7168cbb08513168c60509f7dedf3393b893a798878f774a382ec862974abc  test34-aide/SHA256SUMS
e29c1ec8e942bb51a84da2cef6c36d1e163863b654409af0207992738f4bca5e  test35-auditd/SHA256SUMS
dc56bf779e9010dd1d8606e933503f2a54f4ec3e0c4f6b1bcc7471487a87761f  test36-FINT-4316/SHA256SUMS
e836a41d00d2d1b21c7441d6a40c84a4708a06d1c81be303e786be3d64e79227  test36-FIRE-4512-complement/SHA256SUMS
8de5cf158e4970452361458a7db18b279dba370fd370b2083dafed335d81db4d  test36-FIRE-4512/SHA256SUMS
50d03ef89776493bf2127bf73794bef028b6aa452b50978c3a89b16727788c04  test36-PKGS-7392/SHA256SUMS
```

Le dossier `controle-groupe-adm`, créé après ce relevé lors de l'extraction, a sa propre empreinte dans `preuves-extraits/empreintes-des-dossiers-export.txt`.

## Autres empreintes de référence

| Objet | SHA-256 |
|---|---|
| Base AIDE de labo (`/var/lib/aide-efm/aide.db`) et sa copie figée, inchangées du 13/12 au 14/12 | `a03c0136e9cb65cb79ce08f61f9491723a8cf9f981fe620d8433d22b568e00cd` |
| Base AIDE système, première initialisation (15/12 11:22) | `7bf62bf50648ef8f9ed7a8c652ba71030c1b2b47a7d105e124e904c3641aef5c` |
| Base AIDE système après mise à jour autorisée (15/12) | `4b35b59b5f658cc545fb65a01d532402b6aa95ad14bc73a7e7b210dd9137d441` |

## Vérification

Sur la VM :

```bash
cd /var/local/efm-audit/preuves
sudo sha256sum */SHA256SUMS          # à comparer avec la liste ci-dessus
for d in */; do (cd "$d" && sudo sha256sum -c --quiet SHA256SUMS) && echo "OK $d"; done
```

Dans ce dépôt, chaque dossier d'extraits contient `SHA256SUMS-brut` (copie du fichier d'empreintes de la VM). Les extraits copiés sans modification peuvent être vérifiés avec `sha256sum -c --ignore-missing SHA256SUMS-brut`. Les fichiers marqués `masque` ont été modifiés pour masquer des adresses MAC et ne correspondent donc plus à l'empreinte brute.
