# OpenSkydive · Un’alternativa open source a OpenAI Skydive per Mac

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · **Italiano** · [Nederlands](README.nl.md)

[![OpenSkydive · Un paracadutista sopra le nuvole](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/it/)

Dove si cambia il tipo di grafico? Chiedi a OpenSkydive di mostrarti il comando e poi di usarlo. L’obiettivo è permetterti di controllare il Mac con la voce o la tastiera e di correggere le istruzioni mentre il lavoro procede.

**[Sito del progetto](https://ullrai.github.io/OpenSkydive/it/)** · [Prova nel browser](https://ullrai.github.io/OpenSkydive/#workspace) · [Requisiti del prodotto](docs/PRD.md) · [Interfaccia dell’app per Mac](docs/design.md) · [Architettura](docs/architecture.md)

Il prototipo usa dati di esempio e ha un’interfaccia in inglese. Non richiede un account o una chiave API. Non accede allo schermo o al microfono e non invia email.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="Controllo vocale sopra una nota e una bozza in Mail">
</picture>

## Cosa posso provare nel browser?

- **[Modificare un grafico](https://ullrai.github.io/OpenSkydive/?task=chart#workspace)** · Passa dalle linee alle colonne. Quando appaiono le colonne, chiedi di spostare la legenda a destra. Il tipo di grafico rimane invariato.
- **[Trovare la modalità scura](https://ullrai.github.io/OpenSkydive/?task=theme#workspace)** · Fatti indicare l’impostazione, poi fai clic oppure chiedi all’assistente di attivarla.
- **[Scrivere un’email](https://ullrai.github.io/OpenSkydive/?task=mail#workspace)** · Trasforma gli appunti di un servizio fotografico in una bozza. Chiedi poi di tenere solo l’orario e l’attrezzatura necessaria.

Sposta il puntatore nella finestra di lavoro per riprendere il controllo. Seleziona Resume per continuare o Stop per terminare.

| Modificare un grafico | Trovare la modalità scura |
| --- | --- |
| ![Modificare un grafico](docs/assets/chart.webp) | ![Trovare la modalità scura](docs/assets/appearance.webp) |

## Che differenza c’è rispetto a OpenAI Skydive?

Con il tuo consenso, [OpenAI Skydive](https://openai.com/index/meet-skydive/) può vedere lo schermo e usare le app del Mac. OpenSkydive mette a disposizione il codice del prototipo web, le schermate in SwiftUI e l’architettura per esaminare come viene eseguito ogni passaggio. [Confronta le funzionalità](docs/skydive.md)

| Funzione | Prototipo web | In programma per Mac |
| --- | --- | --- |
| Guida sullo schermo | Evidenzia i pulsanti di esempio | Individuare i comandi sullo schermo autorizzato |
| Comandi | Suggerimenti e parole chiave in inglese | Alternare voce e testo nella stessa sessione |
| Azioni | Modifiche al grafico, all’aspetto e alla bozza | Usare più app e verificare i risultati |
| Privacy | Nessuna chiamata a modelli | Scegliere il fornitore e confermare prima dell’invio |

## Posso installarlo sul Mac?

L’app nativa è ancora in fase di progettazione e non è disponibile per il download. Per la prima versione prevediamo di adattare il pannello mobile, l’acquisizione audio e le scorciatoie da tastiera di [SayKuku](https://github.com/UllrAI/SayKuku). [SayKuku → OpenSkydive](docs/saykuku.md) · [Privacy e statistiche di accesso](docs/privacy.md)

## Come si usa senza connessione?

Scarica il repository da [GitHub](https://github.com/UllrAI/OpenSkydive), estrai i file e apri [docs/index.html](docs/index.html) nel browser. Non serve compilare il progetto.

## Come contribuire

Usa un esempio inventato per spiegare quando cambieresti le istruzioni e quali risultati vorresti conservare. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentazione](docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Icona dell’app">
</picture>

[Apache 2.0](LICENSE) · Progetto indipendente di [UllrAI](https://github.com/UllrAI), senza affiliazione con OpenAI.
