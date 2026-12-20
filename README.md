<p align="center">
  <img src="boringNotch/Assets.xcassets/AppIcon.appiconset/Plinco-256.png" alt="Icône de Plinco" width="160">
</p>

<h1 align="center">Plinco</h1>

<p align="center">
  Une Dynamic Island gratuite et open source pour l’encoche de ton Mac.
</p>

Plinco transforme l’encoche du MacBook en espace vivant : musique, calendrier, rappels, fichiers, batterie et indicateurs système y apparaissent sans ouvrir une nouvelle fenêtre.

<!-- Développement en collaboration avec Mohamed Akkour -->
Développement en collaboration avec Mohamed Akkour

Pourquoi payer pour ton encoche ? Plinco est l’alternative gratuite et open source aux applications payantes qui transforment l’encoche du Mac en Dynamic Island : musique, calendrier, fichiers, batterie et indicateurs système, directement dans l’encoche, sans abonnement.

## Fonctions

- Contrôles musicaux et visualiseur
- Calendrier et rappels
- Étagère de fichiers avec AirDrop
- Remplacement des HUD de volume, luminosité et rétroéclairage
- Indicateurs de batterie et de charge
- Miroir caméra optionnel
- Réglages de taille et de comportement de l’encoche
- macOS 14 Sonoma ou plus, sur Mac Apple Silicon ou Intel

## État du projet

Plinco 1.0.0 est disponible gratuitement : [télécharge Plinco.dmg](https://github.com/demdold/Plinco/releases/tag/v1.0.0), glisse Plinco dans Applications, puis passe le curseur sur l’encoche.

Sans notarisation Apple, macOS peut afficher un avertissement au premier lancement : va dans Réglages Système → Confidentialité et sécurité → Ouvrir quand même.

## Compiler depuis les sources

Prérequis pour développer :

- macOS 15.6 ou plus
- Xcode 26 ou plus

Ouvre ensuite le projet Xcode. Le nom interne du projet reste temporairement `boringNotch.xcodeproj`, mais le produit compilé s’appelle `Plinco.app`.

```bash
open boringNotch.xcodeproj
```

Un workflow GitHub Actions manuel, **Build free macOS app**, compile aussi l’app en Release, crée `Plinco.dmg` et publie le DMG ainsi que son empreinte SHA-256 comme artefacts.

## Origine et licence

Plinco est un fork modifié de [Boring Notch](https://github.com/TheBoredTeam/boring.notch), récupéré au commit `b7611bb`. Les modifications propres à Plinco sont décrites dans [PLINCO_NOTICE.md](PLINCO_NOTICE.md).

Plinco n’est affiliée ni à Boring Notch ni à Alcove.

Le projet est distribué sous licence [GNU GPL v3.0](LICENSE). Les licences des composants tiers sont conservées dans [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES).
