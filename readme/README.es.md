# OpenSkydive · Una alternativa de código abierto a OpenAI Skydive

[Edición de escritorio local para Linux, Windows y macOS](../desktop/README.md) · [Control autónomo y Wayland](../desktop/README.md#control-autónomo-local)

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ ¡Dale una estrella a OpenSkydive en GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Un paracaidista sobre las nubes](../docs/assets/openskydive.webp)](https://openskydive.run/es/)

**[NATIVE macOS · Vista previa para Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
La versión tiene una firma ad hoc y no está notarizada por Apple.

¿Dónde se cambia el tipo de gráfico? Pide a OpenSkydive que te señale el botón y luego que haga el cambio. Queremos que puedas controlar tu Mac por voz o por escrito y corregir las instrucciones sobre la marcha.

**[Sitio web](https://openskydive.run/es/)** · [Probar en el navegador](https://openskydive.run/es/demo/) · [Requisitos del producto](../docs/PRD.md) · [Comparativa](https://openskydive.run/es/openai-skydive/) · [Código fuente](https://openskydive.run/es/openai-skydive/#source) · [Diseño de la app para Mac](../docs/design.md) · [Arquitectura](../docs/architecture.md)

La interfaz está en inglés y utiliza datos de ejemplo. No necesitas una cuenta ni una clave de API. El prototipo no accede a tu pantalla ni al micrófono y no envía correos.

## ¿Qué puedo probar en el navegador?

- **[Editar un gráfico](https://openskydive.run/es/demo/?task=chart#workspace)** · Cambia las líneas por columnas. Cuando aparezcan las columnas, pide que la leyenda se mueva a la derecha. El tipo de gráfico se conserva.
- **[Encontrar el modo oscuro](https://openskydive.run/es/demo/?task=theme#workspace)** · Mira dónde está el ajuste. Puedes activarlo con un clic o pedírselo al asistente.
- **[Redactar un correo](https://openskydive.run/es/demo/?task=mail#workspace)** · Convierte las notas de una sesión de fotos en un borrador y pide que solo se incluyan la hora y el equipo necesario.

| Localizar el tipo de gráfico | Conservar las barras y mover la leyenda a la derecha |
| --- | --- |
| ![Localizar el tipo de gráfico](../docs/assets/guide.webp) | ![Conservar las barras y mover la leyenda a la derecha](../docs/assets/chart.webp) |
| **Encontrar el modo oscuro** | **Redactar un correo** |
| ![Encontrar el modo oscuro](../docs/assets/appearance.webp) | ![Redactar un correo](../docs/assets/mail.webp) |

Pulsa el ala y escribe palabras clave en inglés. Prueba `bars` y luego `right` en el gráfico, `dark` en los ajustes o `draft` y luego `gear` en Mail. La voz es simulada.

Mueve el puntero a la ventana de trabajo para pausar. Pulsa **Resume** para continuar o **Stop** para terminar. Con el campo vacío también puedes pulsar **Esc** dos veces en un segundo.

## ¿En qué se diferencia de OpenAI Skydive?

Con tu permiso, [OpenAI Skydive](https://openai.com/index/meet-skydive/) puede ver la pantalla y manejar las apps del Mac. OpenSkydive publica el código del prototipo web, los diseños en SwiftUI y la arquitectura para que puedas examinar cómo se ejecuta cada paso. [Comparar funciones](../docs/skydive.md)

| Función | Prototipo web | Vista previa para Mac |
| --- | --- | --- |
| Guía en pantalla | Señala botones de ejemplo | El modo guía señala el control en la ventana activa sin hacer clic. |
| Entrada | Sugerencias y palabras clave en inglés | Mantén pulsado el atajo para hablar o escribe una corrección. El Mac transcribe tu voz. |
| Acciones | Cambios en el gráfico, el aspecto y el borrador | Al reanudar, comprueba la ventana antes de continuar con las acciones compatibles. |
| Privacidad | Sin llamadas a modelos | Puedes excluir apps. Las consultas visuales envían una captura de la ventana activa a OpenRouter. |

## ¿Puedo instalar OpenSkydive en mi Mac?

En macOS 14 o posterior puedes compilar la [versión preliminar para Mac](../docs/mac.md). Prueba el gráfico sin conexión y añade tu clave de OpenRouter para pedir indicaciones y corregir acciones por voz o texto. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Privacidad y estadísticas de visitas](../docs/privacy.md)

## ¿Cómo se usa sin conexión?

Descarga el repositorio de [GitHub](https://github.com/UllrAI/OpenSkydive), descomprime el archivo y abre [docs/index.html](../docs/index.html) en el navegador. No hace falta compilar nada.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Desarrollo

[Código de la demo](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Pruebas](../docs/testing.md) · [Sitio web](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/es/)

## Cómo colaborar

Usa un ejemplo ficticio para explicar en qué momento cambiarías las instrucciones y qué parte del resultado debería conservarse. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Documentación](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · Icono de la app">
</picture>

[Apache 2.0](../LICENSE) · Proyecto independiente de [UllrAI](https://github.com/UllrAI), sin afiliación con OpenAI.

Para dictar texto en tu Mac, prueba [SayKuku](https://github.com/UllrAI/SayKuku).
