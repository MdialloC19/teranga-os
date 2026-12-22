# Plan de travail TérangaOS

État au 22 décembre 2026. Objectif immédiat : une image Desktop installable et testée en VM, puis une identité visuelle Téranga personnalisable pour les organisations et un assistant textuel/vocal facultatif.

## Point de reprise

Les corrections sont sur la branche `fix/live-installer-security-20261221`, à partir de `7fabb34`. Le constructeur commun, le guide d'installation et les tests sont préparés. Les 24 tests locaux passent. La dernière construction Linux s'est arrêtée sur des erreurs DNS et des délais de connexion aux dépôts Debian ; aucune nouvelle ISO n'a été produite. Le lancement Docker avec volume persistant est testé avec un client simulé ; son exécution réelle reste à valider.

L'ancienne ISO du 28 avril démarre jusqu'à LightDM, mais les deux connexions essayées sont refusées. Ce résultat ne valide pas les corrections. La nouvelle VM de validation est préparée, avec un disque vierge de 40 Go et son câble réseau débranché.

## Ordre de réalisation

| Jalon | Travail | Critère de fin |
| --- | --- | --- |
| 1 — Image et installation | Reprendre les téléchargements, produire l'ISO et sa somme de contrôle, vérifier le live puis installer | Bureau accessible ; compte personnel utilisable après redémarrage sans ISO ; contrôles du guide réussis |
| 2 — Qualité du socle | Compléter les tests des modules et l'audit existant ; valider BIOS puis UEFI | Échecs bloquants en CI ; résultats de tests VM conservés ; limites matérielles documentées |
| 3 — Identité et personnalisation | Définir la charte Téranga et les profils d'organisation : nom, logo, fond d'écran, favoris et applications | Charte et maquettes relues ; deux profils distincts construits depuis les mêmes sources ; choix utilisateur préservés après mise à jour |
| 4 — Diffusion et maintenance | Paquet CLI, dépôt APT signé, téléchargements documentés et traductions | Mise à jour testée sur une VM installée ; artefacts identifiables ; procédure de récupération documentée |
| 5 — Assistant Téranga | Prototyper l'aide textuelle, puis la voix et un modèle conversationnel facultatif | Démonstration sur système installé ; fonctions locales vérifiées hors ligne ; ressources et langues mesurées |

Le jalon 3 commence par le cadrage du format des profils. Le choix du système de gestion de parc et d'identité vient après un premier pilote d'organisation. La base Bookworm et le bureau actuel sont conservés pour terminer le premier essai ; une migration de base nécessite sa propre validation.

La [charte graphique initiale](CHARTE_GRAPHIQUE.md) et le [cadrage de l'assistant](ASSISTANT_IA.md) préparent cette direction. Les maquettes, scénarios et spécifications peuvent avancer en parallèle de la validation du socle. Leurs fonctions ne sont pas encore implémentées et ne bloquent pas une première image de validation sans IA. Les modèles vocaux et conversationnels restent des téléchargements facultatifs séparés de l'ISO.

## Pendant la connexion limitée

- Conserver le conteneur existant `teranga-build-20261221`, son dossier `/var/tmp/teranga-build` et ses caches. Ne pas utiliser de nettoyage Docker ou de suppression de volume pour reprendre ce travail.
- Travailler sur la documentation, les brouillons d'issues, la charte, les scénarios de l'assistant, le format des profils et les tests locaux.
- Attendre la connexion rapide pour relancer le téléchargement et les essais d'installation. Le pare-feu, AppArmor et les mises à jour devront être observés dans la VM démarrée.

## Reprise avec une connexion rapide

Pour continuer l'essai déjà engagé et réutiliser son cache dans le conteneur existant :

```bash
docker start teranga-build-20261221
docker exec -w /work teranga-build-20261221 bash scripts/build-edition.sh --edition desktop --build-root /var/tmp/teranga-build --output-dir /work/build/output
```

Ces commandes supposent que ce conteneur local est toujours présent et que son montage `/work` vise cette copie de travail. Vérifier le montage avant la reprise. Le nouveau parcours `make docker-build` utilise un autre volume nommé : l'import du cache de l'essai existant doit être vérifié avant de changer de parcours, pour éviter de retélécharger les mêmes archives.

Les journaux sont dans `build/logs/`, les images terminées dans `build/output/`. Suivre ensuite le [guide d'installation](INSTALLATION.md), joindre la somme SHA256 et les captures au compte rendu de test, puis faire relire les changements avant publication.

## Tickets à utiliser

Les [brouillons](../.github/issue-drafts/README.md) sont prêts à être repris sur GitHub. Pour les sujets déjà ouverts :

| Ticket | Suite à donner |
| --- | --- |
| [#14 — Audit de sécurité](https://github.com/MdialloC19/teranga-os/issues/14) | Compléter l'audit des modules et vérifier les contrôles dans la VM ; les corrections du build couvrent une partie du sujet |
| [#13 — Tests des modules](https://github.com/MdialloC19/teranga-os/issues/13) | Étendre les 24 tests du build/CLI/Docker aux modules ; la couverture actuelle ne termine pas le ticket |
| [#12 — Dépôt APT du CLI](https://github.com/MdialloC19/teranga-os/issues/12) | Préparer la mise à jour des systèmes installés après le premier essai complet |
| [#7 — Plymouth](https://github.com/MdialloC19/teranga-os/issues/7), [#8 — Fonds d'écran](https://github.com/MdialloC19/teranga-os/issues/8) | Intégrer la personnalisation visuelle au jalon 3 |
| [#9 — Aide du CLI](https://github.com/MdialloC19/teranga-os/issues/9), [#6 — Wolof](https://github.com/MdialloC19/teranga-os/issues/6) | Améliorer l'usage et la localisation avec relecture des traductions |
| [#11 — Site](https://github.com/MdialloC19/teranga-os/issues/11) | Publier des instructions et des téléchargements après validation de l'image |

Le [noyau indépendant reste sous revue (#20)](https://github.com/MdialloC19/teranga-os/issues/20), conformément à la décision existante.
