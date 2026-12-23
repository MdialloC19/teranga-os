# Checklist de validation et release TérangaOS

## Lot interface KDE

- [ ] Menu Applications sans erreur QML.
- [ ] Panneau inférieur centré et raccourcis Windows-friendly.
- [ ] Palette et fond TérangaOS appliqués.
- [ ] Profils Personnel, Entrepreneur, Entreprise et Administration documentés.

## Lot validation ISO/VM

- [ ] `python3 -m unittest tests/test_build.py` passe.
- [ ] ISO construite sur `develop`.
- [ ] SHA256 vérifiée.
- [ ] Démarrage Live validé dans VirtualBox.
- [ ] Réseau NAT et clavier français vérifiés.
- [ ] Installateur démarré puis testé sur disque vierge.

## Lot release

- [ ] Nettoyage des brouillons d’issues après publication des issues réelles.
- [ ] Documentation mise à jour.
- [ ] PR `develop` vers `main` ouverte.
- [ ] Checks GitHub Actions réussis.
- [ ] Fusion dans `main` et publication de l’ISO.
