# OpenSkydive · Un’alternativa open source a OpenAI Skydive per Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · **Italiano** · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Dai una stella a OpenSkydive su GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Un paracadutista sopra le nuvole](../docs/assets/openskydive.webp)](https://openskydive.run/it/)

**[NATIVE macOS · Anteprima Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Questa anteprima ha una firma ad hoc e non è stata autenticata da Apple.

Dove si cambia il tipo di grafico? Chiedi a OpenSkydive di mostrarti il comando e poi di usarlo. L’obiettivo è permetterti di controllare il Mac con la voce o la tastiera e di correggere le istruzioni mentre il lavoro procede.

**[Sito del progetto](https://openskydive.run/it/)** · [Prova nel browser](https://openskydive.run/it/demo/) · [Requisiti del prodotto](../docs/PRD.md) · [Confronto](https://openskydive.run/it/openai-skydive/) · [Codice sorgente](https://openskydive.run/it/openai-skydive/#source) · [Interfaccia dell’app per Mac](../docs/design.md) · [Architettura](../docs/architecture.md)

Il prototipo usa dati di esempio e ha un’interfaccia in inglese. Non richiede un account o una chiave API. Non accede allo schermo o al microfono e non invia email.

## Cosa posso provare nel browser?

- **[Modificare un grafico](https://openskydive.run/it/demo/?task=chart#workspace)** · Passa dalle linee alle colonne. Quando appaiono le colonne, chiedi di spostare la legenda a destra. Il tipo di grafico rimane invariato.
- **[Trovare la modalità scura](https://openskydive.run/it/demo/?task=theme#workspace)** · Fatti indicare l’impostazione, poi fai clic oppure chiedi all’assistente di attivarla.
- **[Scrivere un’email](https://openskydive.run/it/demo/?task=mail#workspace)** · Trasforma gli appunti di un servizio fotografico in una bozza. Chiedi poi di tenere solo l’orario e l’attrezzatura necessaria.

| Individua il tipo di grafico | Mantieni le colonne e sposta la legenda a destra |
| --- | --- |
| ![Individua il tipo di grafico](../docs/assets/guide.webp) | ![Mantieni le colonne e sposta la legenda a destra](../docs/assets/chart.webp) |
| **Trova la modalità scura** | **Scrivi un’email** |
| ![Trova la modalità scura](../docs/assets/appearance.webp) | ![Scrivi un’email](../docs/assets/mail.webp) |

Fai clic sull’ala e digita le parole chiave in inglese. Prova `bars` e poi `right` nel grafico, `dark` nelle impostazioni oppure `draft` e poi `gear` in Mail. La voce è simulata.

Sposta il puntatore nella finestra di lavoro per mettere in pausa. **Resume** riprende il lavoro e **Stop** lo interrompe. Con il campo vuoto puoi anche premere **Esc** due volte in un secondo.

## Che differenza c’è rispetto a OpenAI Skydive?

Con il tuo consenso, [OpenAI Skydive](https://openai.com/index/meet-skydive/) può vedere lo schermo e usare le app del Mac. OpenSkydive mette a disposizione il codice del prototipo web, le schermate in SwiftUI e l’architettura per esaminare come viene eseguito ogni passaggio. [Confronta le funzionalità](../docs/skydive.md)

| Funzione | Prototipo web | Anteprima Mac |
| --- | --- | --- |
| Guida sullo schermo | Evidenzia i pulsanti di esempio | La guida indica dove fare clic nella finestra attiva senza intervenire. |
| Comandi | Suggerimenti e parole chiave in inglese | Tieni premuta la scorciatoia per parlare o digita una correzione. La trascrizione avviene sul Mac. |
| Azioni | Modifiche al grafico, all’aspetto e alla bozza | Dopo una pausa, verifica la finestra prima di riprendere le azioni supportate. |
| Privacy | Nessuna chiamata a modelli | Puoi escludere le app. Le richieste visive inviano una schermata della finestra attiva a OpenRouter. |

## Posso installarlo sul Mac?

Da macOS 14 puoi compilare la [versione di anteprima per Mac](../docs/mac.md). Prova il grafico offline, poi aggiungi la chiave OpenRouter per chiedere indicazioni e correggere le azioni con la voce o il testo. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Privacy e statistiche di accesso](../docs/privacy.md)

## Come si usa senza connessione?

Scarica il repository da [GitHub](https://github.com/UllrAI/OpenSkydive), estrai i file e apri [docs/index.html](../docs/index.html) nel browser. Non serve compilare il progetto.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Sviluppo

[Codice della demo](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Verifiche](../docs/testing.md) · [Sito web](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/it/)

## Come contribuire

Usa un esempio inventato per spiegare quando cambieresti le istruzioni e quali risultati vorresti conservare. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentazione](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Icona dell’app">
</picture>

[Apache 2.0](../LICENSE) · Progetto indipendente di [UllrAI](https://github.com/UllrAI), senza affiliazione con OpenAI.

Per dettare sul Mac, prova [SayKuku](https://github.com/UllrAI/SayKuku).
