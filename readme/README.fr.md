# OpenSkydive · Une alternative open source à OpenAI Skydive pour Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Donnez une étoile à OpenSkydive sur GitHub !](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Un parachutiste au-dessus des nuages](../docs/assets/openskydive.webp)](https://openskydive.run/fr/)

**[NATIVE macOS · Aperçu Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Cette version a une signature ad hoc et n’a pas été notariée par Apple.

Où changer le type de graphique ? Demandez à OpenSkydive de vous montrer la commande, puis de faire la modification. Ce projet vise à vous laisser piloter votre Mac à la voix ou au clavier, même si vous changez d’avis en cours de route.

**[Site du projet](https://openskydive.run/fr/)** · [Essayer dans le navigateur](https://openskydive.run/fr/demo/) · [Cahier des charges](../docs/PRD.md) · [Comparatif](https://openskydive.run/fr/openai-skydive/) · [Code source](https://openskydive.run/fr/openai-skydive/#source) · [Interface de l’app Mac](../docs/design.md) · [Architecture](../docs/architecture.md)

Le prototype en anglais utilise des exemples intégrés. Vous n’avez besoin ni de compte ni de clé API. Il n’accède pas à votre écran ou à votre micro et n’envoie aucun e-mail.

## Que peut-on essayer en ligne ?

- **[Modifier un graphique](https://openskydive.run/fr/demo/?task=chart#workspace)** · Passez des courbes aux colonnes. Dès que les colonnes apparaissent, déplacez la légende à droite. Le graphique conserve ses colonnes.
- **[Trouver le mode sombre](https://openskydive.run/fr/demo/?task=theme#workspace)** · Repérez le réglage indiqué, puis cliquez dessus ou demandez à l’assistant de l’activer.
- **[Préparer un e-mail](https://openskydive.run/fr/demo/?task=mail#workspace)** · Transformez les notes d’une séance photo en brouillon, puis ne gardez que l’heure du rendez-vous et le matériel à emporter.

| Repérer le type de graphique | Garder les barres et déplacer la légende à droite |
| --- | --- |
| ![Repérer le type de graphique](../docs/assets/guide.webp) | ![Garder les barres et déplacer la légende à droite](../docs/assets/chart.webp) |
| **Trouver le mode sombre** | **Préparer un e-mail** |
| ![Trouver le mode sombre](../docs/assets/appearance.webp) | ![Préparer un e-mail](../docs/assets/mail.webp) |

Cliquez sur l’aile et tapez les mots-clés anglais. Essayez `bars` puis `right` dans le graphique, `dark` dans les réglages ou `draft` puis `gear` dans Mail. La saisie vocale est simulée.

Placez le pointeur dans la fenêtre de travail pour suspendre la tâche. **Resume** la reprend et **Stop** l’arrête. Si le champ est vide, deux pressions sur **Échap** en une seconde l’arrêtent aussi.

## Quelle différence avec OpenAI Skydive ?

Avec votre accord, [OpenAI Skydive](https://openai.com/index/meet-skydive/) peut voir votre écran et agir dans les apps du Mac. OpenSkydive publie le code du prototype web, les maquettes SwiftUI et les choix d’architecture. Vous pouvez examiner le déroulement de chaque action. [Comparer les fonctionnalités](../docs/skydive.md)

| Fonction | Dans le navigateur | Aperçu Mac |
| --- | --- | --- |
| Guidage à l’écran | Repères dans les fenêtres d’exemple | Le guidage indique où cliquer dans la fenêtre active sans agir. |
| Saisie | Suggestions et mots-clés en anglais | Maintenez le raccourci pour parler ou tapez une correction. La transcription se fait sur le Mac. |
| Actions | Modifier le graphique, l’apparence et le brouillon | Après une pause, la fenêtre est vérifiée avant la reprise des actions prises en charge. |
| Confidentialité | Aucun appel à un modèle | Vous pouvez exclure des apps. Les requêtes visuelles envoient une capture de la fenêtre active à OpenRouter. |

## Peut-on installer OpenSkydive sur Mac ?

Sous macOS 14 ou ultérieur, compilez la [version préliminaire pour Mac](../docs/mac.md). Essayez le graphique hors ligne, puis ajoutez une clé OpenRouter pour demander de l’aide et corriger une action à la voix ou au clavier. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Confidentialité et mesure d’audience](../docs/privacy.md)

## Comment utiliser le prototype hors ligne ?

Téléchargez le dépôt [GitHub](https://github.com/UllrAI/OpenSkydive), décompressez l’archive et ouvrez [docs/index.html](../docs/index.html) dans votre navigateur. Aucune compilation n’est nécessaire.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Développement

[Code de la démo](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Vérifications](../docs/testing.md) · [Site web](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/fr/)

## Contribuer

À partir d’un exemple fictif, précisez à quel moment vous changeriez la consigne et quels résultats vous voudriez conserver. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentation](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Icône de l’app">
</picture>

[Apache 2.0](../LICENSE) · Projet indépendant de [UllrAI](https://github.com/UllrAI), sans affiliation avec OpenAI.

Pour dicter du texte sur Mac, essayez [SayKuku](https://github.com/UllrAI/SayKuku).
