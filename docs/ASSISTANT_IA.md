# Assistant Téranga — cadrage du produit

Proposition de travail du 22 décembre 2026. Aucun assistant conversationnel ou vocal n'est encore intégré à l'ISO. Le nom « Assistant Téranga » est provisoire. Ce document prépare un prototype après validation du système installable.

## Expérience visée

Un panneau accessible depuis le bureau permet de poser une question, de lancer une tâche simple et d'entendre une réponse. Le texte reste utilisable quand le microphone est absent ou désactivé.

Premiers scénarios :

- « Comment me connecter au Wi-Fi ? » : afficher une procédure issue du guide correspondant à la version installée et ouvrir les réglages sur demande.
- « Ouvre LibreOffice » : proposer l'application puis la lancer dans la session utilisateur.
- « Augmente le volume » : modifier le volume dans les limites choisies et afficher le résultat.
- « Lis la réponse » : lire le texte affiché ; permettre d'arrêter immédiatement la lecture.

Les questions sur les documents personnels viennent dans un lot ultérieur, avec sélection explicite du fichier et présentation du traitement choisi.

## Progression

| Lot | Livrable | Critère de passage |
| --- | --- | --- |
| A — Texte et aide | Fenêtre de conversation, recherche dans le guide local, quelques actions définies | Fonctionne sans microphone ; distingue aide, action disponible et demande non prise en charge |
| B — Voix | Bouton parler, transcription modifiable et réponse lue en français | Essais sur plusieurs voix et accents ; annulation possible ; mesure du temps de réponse et de la mémoire |
| C — Conversation locale | Moteur de modèle local facultatif, indépendant de l'interface | Modèle et licence identifiés ; matériel mesuré ; comportement clair si le modèle est absent |
| D — Langues locales | Étude puis pilote avec des locuteurs des langues retenues | Reconnaissance, compréhension et synthèse évaluées séparément ; aucune langue annoncée avant validation |

Le prototype du lot A peut utiliser une recherche locale et des intentions prédéfinies. La conversation libre dépendra d'un modèle choisi et évalué. Un mot d'activation permanent pourra être étudié après le fonctionnement du bouton parler.

## Intégration au bureau

Séparer l'application, les moteurs et les actions pour pouvoir les mettre à jour indépendamment :

```text
Texte ou microphone activé volontairement
    → transcription si nécessaire
    → aide locale / compréhension de la demande
    → proposition de réponse ou d'action autorisée
    → résultat affiché, puis lu si demandé
```

Qt/QML et Kirigami sont des pistes pour l'application ; un lanceur ou un widget Plasma donnera accès au panneau. Le choix des versions doit correspondre au bureau livré. Le socle actuel est Plasma 5.27 : les exemples et dépendances Plasma 6 ne doivent pas être intégrés tels quels. L'application doit aussi fonctionner indépendamment du widget.

Pour la voix, évaluer `whisper.cpp` pour la transcription et Piper pour la synthèse. Pour la conversation locale, évaluer un moteur tel qu'Ollama, déjà mentionné dans la feuille de route du dépôt. Ce sont des candidats, sans dépendance ajoutée ni modèle téléchargé à ce stade. Vérifier séparément les licences du moteur, des modèles et des voix avant redistribution.

## Contrôle par l'utilisateur

- Le prototype s'exécute avec les droits de la session utilisateur. Il traduit les demandes en actions définies ; il n'exécute pas de commandes shell produites librement par un modèle.
- Une action modifiant des fichiers ou des réglages présente ce qui va changer et demande confirmation. Une opération d'administration conserve l'authentification système normale.
- L'enregistrement commence au bouton parler, avec un état visible et une commande d'arrêt. Le texte reconnu peut être corrigé avant une action.
- Les documents et les réponses des modèles sont des données. Ils ne peuvent pas accorder une nouvelle permission ni modifier la liste d'actions autorisées.
- Le mode local n'envoie ni audio ni document à un service distant. Un éventuel mode distant exige une activation explicite et explique les données transmises et les coûts éventuels.
- Ne pas conserver les enregistrements ou transcriptions par défaut. Prévoir un historique facultatif et effaçable.

## Connexions limitées et matériel

L'assistant est un composant facultatif. Les modèles ne gonflent pas l'ISO de base. Leur installation affiche la taille, la licence et le matériel recommandé après mesure, et exige un téléchargement volontaire. Une connexion redevenue disponible ne déclenche pas automatiquement un téléchargement lourd.

L'aide locale et les actions prédéfinies doivent rester disponibles sans modèle conversationnel. Une conversation entièrement locale exige des ressources supplémentaires à mesurer ; aucune promesse de fluidité sur une VM de 4 Go ou un ancien PC n'est faite avant essai. Un modèle absent ou un service indisponible doit donner une explication utilisable, sans bloquer le bureau.

Le français constitue le premier pilote proposé. Pour le wolof, le pulaar, le sérère ou d'autres langues choisies, identifier des modèles et des voix adaptés, vérifier les licences et tester avec des locuteurs volontaires. Les performances d'un moteur multilingue ne prouvent pas à elles seules la qualité dans une langue donnée.

## Première démonstration attendue

Sur un système installé et stable : ouvrir le panneau, demander de l'aide sur le Wi-Fi, lancer une application, dicter une demande en français, corriger la transcription puis écouter et interrompre la réponse. Retirer le réseau après installation des ressources nécessaires et vérifier les fonctions annoncées comme locales. Consigner matériel, modèles, mémoire et délais observés.

Voir le [brouillon de ticket](../.github/issue-drafts/04-assistant-texte-voix.md) et le [plan général](PLAN_DE_TRAVAIL.md).

## Références techniques

- [KDE : applications Kirigami](https://develop.kde.org/docs/getting-started/kirigami/) et [widgets Plasma](https://develop.kde.org/docs/plasma/widget/setup/).
- [whisper.cpp](https://github.com/ggml-org/whisper.cpp) et [Piper maintenu par OHF Voice](https://github.com/OHF-Voice/piper1-gpl).
- [Exemple de chaîne vocale locale Home Assistant](https://www.home-assistant.io/voice_control/voice_remote_local_assistant) : référence d'architecture, sans intégration domotique prévue dans TérangaOS.
