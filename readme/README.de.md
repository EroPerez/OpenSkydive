# OpenSkydive · Eine Open-Source-Alternative zu OpenAI Skydive für den Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
**Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Gib OpenSkydive auf GitHub einen Stern!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Ein Fallschirmspringer über den Wolken](../docs/assets/openskydive.webp)](https://openskydive.run/de/)

**[NATIVE macOS · Mac-Vorschau ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Die Vorschau ist ad hoc signiert und wurde von Apple nicht notarisiert.

Wo lässt sich der Diagrammtyp ändern? Lass dir die Stelle zeigen und gib dann die Änderung in Auftrag. Mit OpenSkydive sollst du deinen Mac per Sprache oder Text steuern und auch während der Ausführung eingreifen können.

**[Website](https://openskydive.run/de/)** · [Im Browser ausprobieren](https://openskydive.run/de/demo/) · [Produktanforderungen](../docs/PRD.md) · [Vergleich](https://openskydive.run/de/openai-skydive/) · [Quellcode](https://openskydive.run/de/openai-skydive/#source) · [Oberfläche der Mac-App](../docs/design.md) · [Architektur](../docs/architecture.md)

Der englischsprachige Prototyp verwendet Beispieldaten. Du brauchst weder ein Konto noch einen API-Schlüssel. Er greift nicht auf deinen Bildschirm oder dein Mikrofon zu und versendet keine E-Mails.

## Was kann ich im Browser ausprobieren?

- **[Diagramm bearbeiten](https://openskydive.run/de/demo/?task=chart#workspace)** · Wechsle vom Linien- zum Säulendiagramm. Sobald die Säulen erscheinen, verschiebe die Legende nach rechts. Die Säulen bleiben erhalten.
- **[Dunkelmodus finden](https://openskydive.run/de/demo/?task=theme#workspace)** · Lass dir die Einstellung zeigen. Du kannst sie selbst anklicken oder den Assistenten umschalten lassen.
- **[E-Mail entwerfen](https://openskydive.run/de/demo/?task=mail#workspace)** · Übernimm den Fototermin aus der Notiz in eine E-Mail. Kürze den Entwurf anschließend auf Uhrzeit und Ausrüstung.

| Diagrammtyp finden | Säulen behalten und Legende nach rechts verschieben |
| --- | --- |
| ![Diagrammtyp finden](../docs/assets/guide.webp) | ![Säulen behalten und Legende nach rechts verschieben](../docs/assets/chart.webp) |
| **Dunkelmodus finden** | **E-Mail entwerfen** |
| ![Dunkelmodus finden](../docs/assets/appearance.webp) | ![E-Mail entwerfen](../docs/assets/mail.webp) |

Klicke auf den Flügel und tippe englische Stichwörter ein. Probiere `bars` und dann `right` im Diagramm, `dark` in den Einstellungen oder `draft` und dann `gear` in Mail. Die Spracheingabe ist simuliert.

Bewege den Zeiger ins Arbeitsfenster, um zu pausieren. **Resume** setzt die Aufgabe fort, **Stop** beendet sie. Bei leerem Eingabefeld kannst du auch zweimal innerhalb einer Sekunde **Esc** drücken.

## Wie unterscheidet sich OpenSkydive von OpenAI Skydive?

Mit deiner Erlaubnis kann [OpenAI Skydive](https://openai.com/index/meet-skydive/) den Bildschirminhalt erfassen und Mac-Apps bedienen. Bei OpenSkydive kannst du heute den Browserprototyp ausprobieren und den Quellcode der SwiftUI-Entwürfe sowie die Architektur einsehen. [Funktionen vergleichen](../docs/skydive.md)

| Funktion | Heute im Browser | Mac-Vorschau |
| --- | --- | --- |
| Orientierung | Hinweise in Beispielfenstern | Im Hinweismodus zeigt die App auf ein Bedienelement im aktiven Fenster, ohne zu klicken. |
| Eingabe | Englische Vorschläge und Stichwörter | Zum Sprechen die Tastenkombination halten oder Korrekturen tippen. Die Spracherkennung läuft auf dem Mac. |
| App-Steuerung | Diagramm, Darstellung und Entwurf ändern | Pausieren und unterstützte Aktionen nach einer erneuten Fensterprüfung fortsetzen. |
| Datenschutz | Keine Modellaufrufe | Apps lassen sich ausschließen. Bei Bildanfragen geht ein Bild des aktiven Fensters an OpenRouter. |

## Kann ich OpenSkydive auf dem Mac installieren?

Ab macOS 14 kannst du die [Mac-Vorschau](../docs/mac.md) aus dem Quellcode bauen. Probiere das Diagramm offline aus. Mit einem OpenRouter-Schlüssel kannst du per Sprache oder Text nach dem nächsten Schritt fragen und laufende Aktionen korrigieren. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Datenschutz und Zugriffsstatistik](../docs/privacy.md)

## Wie funktioniert die Offline-Nutzung?

Lade das Repository von [GitHub](https://github.com/UllrAI/OpenSkydive) herunter, entpacke es und öffne [docs/index.html](../docs/index.html) im Browser. Ein Build ist nicht erforderlich.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Entwicklung

[Democode](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Prüfplan](../docs/testing.md) · [Website](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/de/)

## Mitwirken

Beschreibe anhand eines fiktiven Beispiels, wann du eine Anweisung ändern würdest und welches Ergebnis erhalten bleiben soll. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Dokumentation](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · App-Symbol">
</picture>

[Apache 2.0](../LICENSE) · Ein unabhängiges Projekt von [UllrAI](https://github.com/UllrAI) ohne Verbindung zu OpenAI.

Zum Diktieren auf dem Mac empfehlen wir [SayKuku](https://github.com/UllrAI/SayKuku).
