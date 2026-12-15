# OpenSkydive · Eine Open-Source-Alternative zu OpenAI Skydive für den Mac

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
**Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive · Ein Fallschirmspringer über den Wolken](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/de/)

Wo lässt sich der Diagrammtyp ändern? Lass dir die Stelle zeigen und gib dann die Änderung in Auftrag. Mit OpenSkydive sollst du deinen Mac per Sprache oder Text steuern und auch während der Ausführung eingreifen können.

**[Website](https://ullrai.github.io/OpenSkydive/de/)** · [Im Browser ausprobieren](https://ullrai.github.io/OpenSkydive/#workspace) · [Produktanforderungen](docs/PRD.md) · [Oberfläche der Mac-App](docs/design.md) · [Architektur](docs/architecture.md)

Der englischsprachige Prototyp verwendet Beispieldaten. Du brauchst weder ein Konto noch einen API-Schlüssel. Er greift nicht auf deinen Bildschirm oder dein Mikrofon zu und versendet keine E-Mails.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="Die schwebende Sprachsteuerung über einer Notiz und einem E-Mail-Entwurf">
</picture>

## Was kann ich im Browser ausprobieren?

- **[Diagramm bearbeiten](https://ullrai.github.io/OpenSkydive/?task=chart#workspace)** · Wechsle vom Linien- zum Säulendiagramm. Sobald die Säulen erscheinen, verschiebe die Legende nach rechts. Die Säulen bleiben erhalten.
- **[Dunkelmodus finden](https://ullrai.github.io/OpenSkydive/?task=theme#workspace)** · Lass dir die Einstellung zeigen. Du kannst sie selbst anklicken oder den Assistenten umschalten lassen.
- **[E-Mail entwerfen](https://ullrai.github.io/OpenSkydive/?task=mail#workspace)** · Übernimm den Fototermin aus der Notiz in eine E-Mail. Kürze den Entwurf anschließend auf Uhrzeit und Ausrüstung.

Bewege den Mauszeiger ins Arbeitsfenster, um selbst zu übernehmen. Mit Resume geht es weiter, mit Stop beendest du die Aufgabe.

| Diagramm bearbeiten | Dunkelmodus finden |
| --- | --- |
| ![Diagramm bearbeiten](docs/assets/chart.webp) | ![Dunkelmodus finden](docs/assets/appearance.webp) |

## Wie unterscheidet sich OpenSkydive von OpenAI Skydive?

Mit deiner Erlaubnis kann [OpenAI Skydive](https://openai.com/index/meet-skydive/) den Bildschirminhalt erfassen und Mac-Apps bedienen. Bei OpenSkydive kannst du heute den Browserprototyp ausprobieren und den Quellcode der SwiftUI-Entwürfe sowie die Architektur einsehen. [Funktionen vergleichen](docs/skydive.md)

| Funktion | Heute im Browser | Für die Mac-App geplant |
| --- | --- | --- |
| Orientierung | Hinweise in Beispielfenstern | Bedienelemente auf dem freigegebenen Bildschirm erkennen |
| Eingabe | Englische Vorschläge und Stichwörter | Sprache und Text in derselben Sitzung kombinieren |
| App-Steuerung | Diagramm, Darstellung und Entwurf ändern | App-übergreifend klicken, scrollen, tippen und Ergebnisse prüfen |
| Datenschutz | Keine Modellaufrufe | Anbieter wählen und den Versand ausdrücklich bestätigen |

## Kann ich OpenSkydive auf dem Mac installieren?

Die native App ist noch in der Entwurfsphase. Ein Installationspaket gibt es noch nicht. Für die erste Version wollen wir das schwebende Fenster, die Audioaufnahme und die Tastenkürzel von [SayKuku](https://github.com/UllrAI/SayKuku) anpassen. [SayKuku → OpenSkydive](docs/saykuku.md) · [Datenschutz und Zugriffsstatistik](docs/privacy.md)

## Wie funktioniert die Offline-Nutzung?

Lade das Repository von [GitHub](https://github.com/UllrAI/OpenSkydive) herunter, entpacke es und öffne [docs/index.html](docs/index.html) im Browser. Ein Build ist nicht erforderlich.

## Mitwirken

Beschreibe anhand eines fiktiven Beispiels, wann du eine Anweisung ändern würdest und welches Ergebnis erhalten bleiben soll. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Dokumentation](docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · App-Symbol">
</picture>

[Apache 2.0](LICENSE) · Ein unabhängiges Projekt von [UllrAI](https://github.com/UllrAI) ohne Verbindung zu OpenAI.
