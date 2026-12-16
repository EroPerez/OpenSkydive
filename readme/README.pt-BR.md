# OpenSkydive · Uma alternativa de código aberto ao OpenAI Skydive para Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Português (Brasil)** · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Dê uma estrela ao OpenSkydive no GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Paraquedista acima das nuvens](../docs/assets/openskydive.webp)](https://openskydive.run/pt-br/)

**[NATIVE macOS · Prévia para Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Esta prévia tem assinatura ad hoc e não foi autenticada pela Apple.

Onde fica a opção de trocar o tipo de gráfico? Peça ao OpenSkydive para mostrar o botão e depois fazer a alteração. A proposta é controlar o Mac por voz ou texto e ajustar as instruções enquanto a tarefa está em andamento.

**[Site do projeto](https://openskydive.run/pt-br/)** · [Testar no navegador](https://openskydive.run/pt-br/demo/) · [Requisitos do produto](../docs/PRD.md) · [Comparação](https://openskydive.run/pt-br/openai-skydive/) · [Código-fonte](https://openskydive.run/pt-br/openai-skydive/#source) · [Design do app para Mac](../docs/design.md) · [Arquitetura](../docs/architecture.md)

A interface está em inglês e usa dados de exemplo. Você não precisa de conta nem de chave de API. O protótipo não acessa sua tela ou seu microfone e não envia e-mails.

## O que posso testar no navegador?

- **[Editar um gráfico](https://openskydive.run/pt-br/demo/?task=chart#workspace)** · Troque as linhas por colunas. Quando as colunas aparecerem, peça para mover a legenda para a direita. O gráfico continua em colunas.
- **[Encontrar o modo escuro](https://openskydive.run/pt-br/demo/?task=theme#workspace)** · Veja onde fica o ajuste. Você pode clicar nele ou pedir ao assistente que o ative.
- **[Escrever um e-mail](https://openskydive.run/pt-br/demo/?task=mail#workspace)** · Transforme as notas de uma sessão de fotos em um rascunho. Depois, peça para manter apenas o horário e os equipamentos necessários.

| Localizar o tipo de gráfico | Manter as colunas e mover a legenda para a direita |
| --- | --- |
| ![Localizar o tipo de gráfico](../docs/assets/guide.webp) | ![Manter as colunas e mover a legenda para a direita](../docs/assets/chart.webp) |
| **Encontrar o modo escuro** | **Escrever um e-mail** |
| ![Encontrar o modo escuro](../docs/assets/appearance.webp) | ![Escrever um e-mail](../docs/assets/mail.webp) |

Clique na asa e digite palavras-chave em inglês. Use `bars` e depois `right` no gráfico, `dark` nos ajustes ou `draft` e depois `gear` no Mail. A entrada de voz é simulada.

Mova o ponteiro para a janela de trabalho para pausar. Clique em **Resume** para continuar ou **Stop** para encerrar. Com o campo vazio, pressionar **Esc** duas vezes em um segundo também encerra a tarefa.

## Qual é a diferença entre o OpenSkydive e o OpenAI Skydive?

Com sua permissão, o [OpenAI Skydive](https://openai.com/index/meet-skydive/) pode ver a tela e interagir com os apps do Mac. O OpenSkydive disponibiliza o código do protótipo web, as telas em SwiftUI e a documentação da arquitetura para você examinar cada etapa. [Comparar recursos](../docs/skydive.md)

| Recurso | Protótipo web | Prévia para Mac |
| --- | --- | --- |
| Orientação na tela | Destaques nas janelas de exemplo | O modo de orientação mostra onde clicar na janela ativa sem executar ações. |
| Entrada | Sugestões e palavras-chave em inglês | Segure o atalho para falar ou digite uma correção. A transcrição é feita no Mac. |
| Ações | Alterar o gráfico, a aparência e o rascunho | Ao retomar, o app verifica a janela antes de continuar as ações compatíveis. |
| Privacidade | Sem chamadas a modelos | Você pode excluir apps da captura. Consultas visuais enviam uma imagem da janela ativa ao OpenRouter. |

## Já posso instalar no Mac?

No macOS 14 ou posterior, compile a [prévia para Mac](../docs/mac.md). Experimente o gráfico offline e adicione sua chave da OpenRouter para pedir orientações e corrigir ações por voz ou texto. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Privacidade e estatísticas de acesso](../docs/privacy.md)

## Como usar sem internet?

Baixe o repositório do [GitHub](https://github.com/UllrAI/OpenSkydive), descompacte o arquivo e abra [docs/index.html](../docs/index.html) no navegador. Não é preciso compilar o projeto.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Desenvolvimento

[Código da demo](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Testes](../docs/testing.md) · [Site](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/pt-br/)

## Como contribuir

Use um exemplo fictício para contar em que momento você mudaria o pedido e o que deveria permanecer igual. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentação](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Ícone do app">
</picture>

[Apache 2.0](../LICENSE) · Projeto independente da [UllrAI](https://github.com/UllrAI), sem vínculo com a OpenAI.

Para ditar texto no Mac, experimente o [SayKuku](https://github.com/UllrAI/SayKuku).
