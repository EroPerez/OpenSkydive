# OpenSkydive · Uma alternativa de código aberto ao OpenAI Skydive para Mac

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Português (Brasil)** · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive · Paraquedista acima das nuvens](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/pt-br/)

Onde fica a opção de trocar o tipo de gráfico? Peça ao OpenSkydive para mostrar o botão e depois fazer a alteração. A proposta é controlar o Mac por voz ou texto e ajustar as instruções enquanto a tarefa está em andamento.

**[Site do projeto](https://ullrai.github.io/OpenSkydive/pt-br/)** · [Testar no navegador](https://ullrai.github.io/OpenSkydive/#workspace) · [Requisitos do produto](docs/PRD.md) · [Design do app para Mac](docs/design.md) · [Arquitetura](docs/architecture.md)

A interface está em inglês e usa dados de exemplo. Você não precisa de conta nem de chave de API. O protótipo não acessa sua tela ou seu microfone e não envia e-mails.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="Controle de voz flutuante acima do app Notas e de um rascunho no Mail">
</picture>

## O que posso testar no navegador?

- **[Editar um gráfico](https://ullrai.github.io/OpenSkydive/?task=chart#workspace)** · Troque as linhas por colunas. Quando as colunas aparecerem, peça para mover a legenda para a direita. O gráfico continua em colunas.
- **[Encontrar o modo escuro](https://ullrai.github.io/OpenSkydive/?task=theme#workspace)** · Veja onde fica o ajuste. Você pode clicar nele ou pedir ao assistente que o ative.
- **[Escrever um e-mail](https://ullrai.github.io/OpenSkydive/?task=mail#workspace)** · Transforme as notas de uma sessão de fotos em um rascunho. Depois, peça para manter apenas o horário e os equipamentos necessários.

Mova o ponteiro para a janela de trabalho para assumir o controle. Selecione Resume para continuar ou Stop para encerrar a tarefa.

| Editar um gráfico | Encontrar o modo escuro |
| --- | --- |
| ![Editar um gráfico](docs/assets/chart.webp) | ![Encontrar o modo escuro](docs/assets/appearance.webp) |

## Qual é a diferença entre o OpenSkydive e o OpenAI Skydive?

Com sua permissão, o [OpenAI Skydive](https://openai.com/index/meet-skydive/) pode ver a tela e interagir com os apps do Mac. O OpenSkydive disponibiliza o código do protótipo web, as telas em SwiftUI e a documentação da arquitetura para você examinar cada etapa. [Comparar recursos](docs/skydive.md)

| Recurso | Protótipo web | Planejado para o Mac |
| --- | --- | --- |
| Orientação na tela | Destaques nas janelas de exemplo | Identificar controles na tela autorizada |
| Entrada | Sugestões e palavras-chave em inglês | Alternar entre voz e texto na mesma sessão |
| Ações | Alterar o gráfico, a aparência e o rascunho | Clicar, rolar, digitar e conferir o resultado em vários apps |
| Privacidade | Sem chamadas a modelos | Escolher o provedor e confirmar antes de enviar |

## Já posso instalar no Mac?

O app nativo está em fase de design e ainda não tem instalador. A primeira versão deve aproveitar o painel flutuante, a captura de áudio e os atalhos de teclado do [SayKuku](https://github.com/UllrAI/SayKuku). [SayKuku → OpenSkydive](docs/saykuku.md) · [Privacidade e estatísticas de acesso](docs/privacy.md)

## Como usar sem internet?

Baixe o repositório do [GitHub](https://github.com/UllrAI/OpenSkydive), descompacte o arquivo e abra [docs/index.html](docs/index.html) no navegador. Não é preciso compilar o projeto.

## Como contribuir

Use um exemplo fictício para contar em que momento você mudaria o pedido e o que deveria permanecer igual. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentação](docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Ícone do app">
</picture>

[Apache 2.0](LICENSE) · Projeto independente da [UllrAI](https://github.com/UllrAI), sem vínculo com a OpenAI.
