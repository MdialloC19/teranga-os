# [Cadrage] Prototyper un assistant Téranga textuel puis vocal

## Problem

Le mainteneur souhaite une assistance intégrée au bureau pour demander de l'aide et effectuer des tâches courantes au texte ou à la voix. Le dépôt mentionne une IA locale dans la feuille de route, sans assistant implémenté.

## Proposed Solution

Suivre `docs/ASSISTANT_IA.md` : application accessible depuis KDE, aide locale et actions prédéfinies, puis bouton parler, transcription modifiable et synthèse vocale. Français pour le premier pilote proposé ; langues locales après évaluation avec des locuteurs.

## Alternatives Considered

Un service distant réduit les besoins de calcul locaux mais dépend du réseau et implique un transfert de données et un coût éventuel. Un moteur local facultatif préserve le fonctionnement hors ligne après installation des ressources, avec une consommation mémoire et des délais à mesurer. Garder une aide de base indépendante du modèle conversationnel.

## Critères d'acceptation du prototype

- [ ] Valider le périmètre et les scénarios : aide Wi-Fi, lancement d'application, volume et lecture d'une réponse.
- [ ] Choisir une interface compatible avec la version de Plasma effectivement livrée.
- [ ] Fournir un parcours texte utilisable sans microphone ni modèle conversationnel.
- [ ] Définir les actions autorisées, les confirmations et la conservation des permissions système.
- [ ] Évaluer transcription et voix françaises sur le matériel du pilote ; relever licences, RAM et latence.
- [ ] Afficher les états du microphone et permettre annulation, correction et arrêt de la lecture.
- [ ] Vérifier qu'une sortie de modèle ou un document ne peut pas déclencher une commande arbitraire.
- [ ] Tester hors ligne les fonctions annoncées comme locales, après installation des ressources.
- [ ] Installer les modèles sur demande avec taille et licence affichées ; aucun téléchargement automatique lourd.
- [ ] Consigner les limites et préparer l'étude linguistique suivante, sans annoncer de langue non évaluée.

## Test Case

Desktop amd64 installé en VM, puis machine physique du pilote. Couvrir micro absent/refusé, modèle absent, réseau coupé, transcription erronée, demande ambiguë et annulation. Aucun ajout à l'ISO de base avant mesure et validation.

## Additional Context

Préparer ce cadrage hors ligne ; attendre une connexion rapide pour télécharger les modèles et une ISO installable pour valider l'intégration. L'aide et les contrôles de base ne doivent pas dépendre de l'activation d'un service payant.
