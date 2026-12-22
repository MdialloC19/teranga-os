# [Build] Valider la reprise Docker avec cache persistant

## Problème

Une connexion par partage de téléphone a ralenti puis interrompu les téléchargements Debian. Une recette Docker supprimant son conteneur perd aussi son cache interne si celui-ci n'est pas dans un volume persistant.

## Travail préparé

`scripts/build-in-docker.sh` réutilise une image d'outils locale, monte les sources en lecture seule et conserve le travail Linux dans le volume `terangaos-build-bookworm-amd64`. Le constructeur commun crée un dossier neuf par essai et partage le cache de base et de paquets, protégé par un verrou.

Sept tests avec un client Docker simulé couvrent la réutilisation, les montages et les échecs. Cette couverture ne remplace pas l'exécution réelle du Dockerfile et du parcours de reprise.

## Critères d'acceptation

- [ ] Construire l'image d'outils sur Docker Desktop Intel et vérifier les dépendances.
- [ ] Identifier le cache déjà présent dans le conteneur `teranga-build-20261221`.
- [ ] Tester son import dans le nouveau volume sans supprimer l'original.
- [ ] Terminer une construction via le wrapper et vérifier les sorties sur l'hôte.
- [ ] Interrompre un téléchargement dans un essai dédié puis relancer ; observer la réutilisation des archives complètes.
- [ ] Vérifier que signatures et sommes APT restent contrôlées.
- [ ] Vérifier que deux builds sur le même cache sont refusés proprement.
- [ ] Confirmer que l'échec de build ne produit aucun nouveau fichier d'ISO présenté comme réussi.
- [ ] Consigner l'espace disque utilisé et la procédure de nettoyage volontaire.

## Limites

Le cache de l'essai déjà engagé est dans le conteneur existant. Le nouveau volume ne le contient pas automatiquement : suivre `docs/PLAN_DE_TRAVAIL.md` avant de changer de parcours. Les métadonnées APT et les paquets manquants nécessitent toujours le réseau.
