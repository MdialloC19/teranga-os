# Politique de Sécurité — TérangaOS

## Versions supportées

| Version | Supportée |
|---------|-----------|
| 0.x (Alpha) | ⚠️ Support limité |
| 1.x (future) | ✅ Support complet |

## Signaler une vulnérabilité

**⚠️ Ne signalez JAMAIS une vulnérabilité de sécurité via une issue publique.**

### Comment signaler

1. Envoyez un email à **security@teranga-os.org**
2. Utilisez notre clé PGP (disponible sur `keys.teranga-os.org`)
3. Incluez :
   - Description de la vulnérabilité
   - Étapes de reproduction
   - Impact potentiel
   - Suggestion de correction (si possible)

### Délais de réponse

| Étape | Délai |
|-------|-------|
| Accusé de réception | 48h |
| Évaluation initiale | 7 jours |
| Correctif (critique) | 72h après confirmation |
| Correctif (important) | 30 jours |
| Correctif (faible) | 90 jours |

### Divulgation responsable

Nous suivons une politique de divulgation responsable de 90 jours. Après correction, nous publions un avis de sécurité dans `CHANGELOG.md` et via notre canal Matrix.

## Mesures de sécurité intégrées

TérangaOS intègre les mesures suivantes par défaut :

- Chiffrement disque (LUKS) disponible pendant le partitionnement
- AppArmor activé
- Firewall UFW activé
- Mises à jour de sécurité automatiques
- Pas de services réseau ouverts par défaut
- Pas de compte root distant

## Remerciements

Nous remercions publiquement (avec accord) les chercheurs en sécurité qui signalent des vulnérabilités de manière responsable.

## Comptes live et installés (pipeline 0.1.1-alpha)

Le compte **user / live** est public et limité à la démonstration depuis l'ISO. Il est créé au démarrage live, avec des droits d'administration pour l'essai. Debian Installer démarre séparément, copie l'image et demande un compte personnel sans mot de passe prédéfini. Le compte live n'est pas précréé dans le système de fichiers de l'ISO. La validation de la séparation des comptes après installation est un critère bloquant de publication.

Le preseed ne renseigne ni identifiants personnels ni confirmations d'effacement du disque. Le chiffrement se choisit pendant l'installation. Le trousseau de mots de passe conserve le comportement de la distribution. Les mises à jour automatiques ciblent explicitement Debian Bookworm Security, même quand l'identité visuelle du système est TérangaOS.

Voir le [guide d'installation](docs/INSTALLATION.md) et ses contrôles après installation. Ces choix de configuration ne constituent pas une certification de sécurité.
