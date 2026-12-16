# OpenSkydive · Een opensource-alternatief voor OpenAI Skydive op de Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · **Nederlands**<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Geef OpenSkydive een ster op GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Een parachutist boven de wolken](../docs/assets/openskydive.webp)](https://openskydive.run/nl/)

**[NATIVE macOS · Mac-preview ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Deze preview is ad hoc ondertekend en niet door Apple genotariseerd.

Waar verander je het grafiektype? Vraag OpenSkydive de knop aan te wijzen en daarna de wijziging uit te voeren. We werken aan een assistent waarmee je je Mac via spraak of tekst bedient en tussendoor je instructies kunt aanpassen.

**[Website](https://openskydive.run/nl/)** · [Probeer in je browser](https://openskydive.run/nl/demo/) · [Productvereisten](../docs/PRD.md) · [Vergelijking](https://openskydive.run/nl/openai-skydive/) · [Broncode](https://openskydive.run/nl/openai-skydive/#source) · [Ontwerp van de Mac-app](../docs/design.md) · [Architectuur](../docs/architecture.md)

Het Engelstalige prototype werkt met voorbeeldgegevens. Je hebt geen account of API-sleutel nodig. Het leest je scherm niet, gebruikt je microfoon niet en verstuurt geen e-mail.

## Wat kan ik in de browser proberen?

- **[Een grafiek bewerken](https://openskydive.run/nl/demo/?task=chart#workspace)** · Verander de lijngrafiek in een kolomgrafiek. Vraag zodra de kolommen verschijnen om de legenda rechts te zetten. De kolommen blijven staan.
- **[De donkere modus vinden](https://openskydive.run/nl/demo/?task=theme#workspace)** · Laat de instelling aanwijzen. Klik er zelf op of vraag de assistent de donkere modus in te schakelen.
- **[Een e-mail opstellen](https://openskydive.run/nl/demo/?task=mail#workspace)** · Maak van de aantekeningen voor een fotosessie een conceptbericht. Laat daarna alleen de afspraaktijd en de benodigde apparatuur staan.

| Het grafiektype vinden | Kolommen behouden en de legenda naar rechts verplaatsen |
| --- | --- |
| ![Het grafiektype vinden](../docs/assets/guide.webp) | ![Kolommen behouden en de legenda naar rechts verplaatsen](../docs/assets/chart.webp) |
| **De donkere modus vinden** | **Een e-mail opstellen** |
| ![De donkere modus vinden](../docs/assets/appearance.webp) | ![Een e-mail opstellen](../docs/assets/mail.webp) |

Klik op de vleugel en typ Engelse trefwoorden. Probeer `bars` en daarna `right` in de grafiek, `dark` in de instellingen of `draft` en daarna `gear` in Mail. Spraakinvoer wordt gesimuleerd.

Beweeg de aanwijzer naar het werkvenster om te pauzeren. Kies **Resume** om verder te gaan of **Stop** om te stoppen. Bij een leeg invoerveld kun je ook binnen één seconde twee keer op **Esc** drukken.

## Wat is het verschil met OpenAI Skydive?

Met jouw toestemming kan [OpenAI Skydive](https://openai.com/index/meet-skydive/) meekijken op je scherm en apps op de Mac bedienen. Van OpenSkydive zijn de broncode van het webprototype, de SwiftUI-ontwerpen en de architectuur openbaar. Zo kun je elke stap bekijken. [Vergelijk de functies](../docs/skydive.md)

| Functie | Nu in de browser | Mac-preview |
| --- | --- | --- |
| Schermhulp | Markeringen in voorbeeldvensters | De gids wijst een knop in het actieve venster aan zonder te klikken. |
| Invoer | Engelse suggesties en trefwoorden | Houd de sneltoets ingedrukt om te praten of typ een correctie. Je Mac zet spraak om in tekst. |
| Bediening | Grafiek, weergave en concept wijzigen | Na een pauze controleert de app het venster voordat ondersteunde acties verdergaan. |
| Privacy | Geen modelaanroepen | Je kunt apps uitsluiten. Bij visuele vragen gaat een afbeelding van het actieve venster naar OpenRouter. |

## Kan ik OpenSkydive op mijn Mac installeren?

Vanaf macOS 14 kun je de [Mac-proefversie](../docs/mac.md) zelf bouwen. Oefen offline met de grafiek en voeg een OpenRouter-sleutel toe om met spraak of tekst hulp te vragen en acties bij te sturen. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Privacy en bezoekstatistieken](../docs/privacy.md)

## Hoe gebruik ik het prototype offline?

Download de repository van [GitHub](https://github.com/UllrAI/OpenSkydive), pak het archief uit en open [docs/index.html](../docs/index.html) in je browser. Er is geen build nodig.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Ontwikkeling

[Democode](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Testplan](../docs/testing.md) · [Website](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/nl/)

## Bijdragen

Beschrijf met een fictief voorbeeld wanneer je de opdracht zou aanpassen en welke resultaten je wilt behouden. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentatie](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Appsymbool">
</picture>

[Apache 2.0](../LICENSE) · Een onafhankelijk project van [UllrAI](https://github.com/UllrAI), zonder banden met OpenAI.

Probeer [SayKuku](https://github.com/UllrAI/SayKuku) om tekst te dicteren op je Mac.
