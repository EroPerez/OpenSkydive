# OpenSkydive · Une alternative open source à OpenAI Skydive pour Mac

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive · Un parachutiste au-dessus des nuages](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/fr/)

Où changer le type de graphique ? Demandez à OpenSkydive de vous montrer la commande, puis de faire la modification. Ce projet vise à vous laisser piloter votre Mac à la voix ou au clavier, même si vous changez d’avis en cours de route.

**[Site du projet](https://ullrai.github.io/OpenSkydive/fr/)** · [Essayer dans le navigateur](https://ullrai.github.io/OpenSkydive/#workspace) · [Cahier des charges](docs/PRD.md) · [Interface de l’app Mac](docs/design.md) · [Architecture](docs/architecture.md)

Le prototype en anglais utilise des exemples intégrés. Vous n’avez besoin ni de compte ni de clé API. Il n’accède pas à votre écran ou à votre micro et n’envoie aucun e-mail.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="Commande vocale flottante au-dessus de Notes et d’un brouillon dans Mail">
</picture>

## Que peut-on essayer en ligne ?

- **[Modifier un graphique](https://ullrai.github.io/OpenSkydive/?task=chart#workspace)** · Passez des courbes aux colonnes. Dès que les colonnes apparaissent, déplacez la légende à droite. Le graphique conserve ses colonnes.
- **[Trouver le mode sombre](https://ullrai.github.io/OpenSkydive/?task=theme#workspace)** · Repérez le réglage indiqué, puis cliquez dessus ou demandez à l’assistant de l’activer.
- **[Préparer un e-mail](https://ullrai.github.io/OpenSkydive/?task=mail#workspace)** · Transformez les notes d’une séance photo en brouillon, puis ne gardez que l’heure du rendez-vous et le matériel à emporter.

Déplacez le pointeur dans la fenêtre de travail pour reprendre la main. Choisissez Resume pour continuer ou Stop pour terminer.

| Modifier un graphique | Trouver le mode sombre |
| --- | --- |
| ![Modifier un graphique](docs/assets/chart.webp) | ![Trouver le mode sombre](docs/assets/appearance.webp) |

## Quelle différence avec OpenAI Skydive ?

Avec votre accord, [OpenAI Skydive](https://openai.com/index/meet-skydive/) peut voir votre écran et agir dans les apps du Mac. OpenSkydive publie le code du prototype web, les maquettes SwiftUI et les choix d’architecture. Vous pouvez examiner le déroulement de chaque action. [Comparer les fonctionnalités](docs/skydive.md)

| Fonction | Dans le navigateur | Prévu sur Mac |
| --- | --- | --- |
| Guidage à l’écran | Repères dans les fenêtres d’exemple | Repérer les commandes sur l’écran partagé |
| Saisie | Suggestions et mots-clés en anglais | Alterner voix et texte dans une même session |
| Actions | Modifier le graphique, l’apparence et le brouillon | Agir dans plusieurs apps et vérifier le résultat |
| Confidentialité | Aucun appel à un modèle | Choisir le fournisseur et confirmer avant l’envoi |

## Peut-on installer OpenSkydive sur Mac ?

L’app native est encore en cours de conception. Il n’y a pas encore de programme d’installation. La première version s’appuiera sur le panneau flottant, la capture audio et les raccourcis clavier de [SayKuku](https://github.com/UllrAI/SayKuku). [SayKuku → OpenSkydive](docs/saykuku.md) · [Confidentialité et mesure d’audience](docs/privacy.md)

## Comment utiliser le prototype hors ligne ?

Téléchargez le dépôt [GitHub](https://github.com/UllrAI/OpenSkydive), décompressez l’archive et ouvrez [docs/index.html](docs/index.html) dans votre navigateur. Aucune compilation n’est nécessaire.

## Contribuer

À partir d’un exemple fictif, précisez à quel moment vous changeriez la consigne et quels résultats vous voudriez conserver. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentation](docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Icône de l’app">
</picture>

[Apache 2.0](LICENSE) · Projet indépendant de [UllrAI](https://github.com/UllrAI), sans affiliation avec OpenAI.
