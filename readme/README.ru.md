# OpenSkydive · Альтернатива OpenAI Skydive для Mac с открытым кодом

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · **Русский** · [العربية](README.ar.md)

**[⭐ Поставьте OpenSkydive звезду на GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Парашютист над облаками](../docs/assets/openskydive.webp)](https://openskydive.run/ru/)

**[NATIVE macOS · Версия для Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Это предварительная сборка с подписью ad hoc без нотариального заверения Apple.

Где поменять тип диаграммы? Попросите помощника показать кнопку, а затем изменить график. Цель OpenSkydive — дать вам возможность управлять Mac голосом или с клавиатуры и менять задачу на ходу.

**[Открыть демо](https://openskydive.run/ru/demo/)** · [Сравнение](https://openskydive.run/ru/openai-skydive/) · [Исходный код](https://openskydive.run/ru/openai-skydive/#source) · [Требования к продукту](../docs/PRD.md) · [Интерфейс для Mac](../docs/design.md) · [Архитектура](../docs/architecture.md)

В демо английский интерфейс и учебные данные. Аккаунт и ключ API не нужны. Страница не обращается к моделям ИИ, не видит ваш экран, не включает микрофон и не отправляет письма.

## Что можно попробовать в браузере?

- **[Изменить диаграмму](https://openskydive.run/ru/demo/?task=chart#workspace)** · Замените линии столбцами, затем переместите легенду вправо. Столбцы останутся на месте.
- **[Найти тёмную тему](https://openskydive.run/ru/demo/?task=theme#workspace)** · Посмотрите, где находится настройка. Включите её сами или попросите об этом помощника.
- **[Составить письмо](https://openskydive.run/ru/demo/?task=mail#workspace)** · Соберите черновик из заметок о съёмке. Оставьте время встречи и список оборудования, затем проверьте текст.

| Найти кнопку выбора диаграммы | Сохранить столбцы и сдвинуть легенду вправо |
| --- | --- |
| ![Найти кнопку выбора диаграммы](../docs/assets/guide.webp) | ![Сохранить столбцы и сдвинуть легенду вправо](../docs/assets/chart.webp) |
| **Найти тёмную тему** | **Составить письмо** |
| ![Найти тёмную тему](../docs/assets/appearance.webp) | ![Составить письмо](../docs/assets/mail.webp) |

Нажмите на крыло и введите команду по-английски. Для диаграммы попробуйте `bars`, затем `right`, для оформления — `dark`, а для письма — `draft`, затем `gear`. Голосовой ввод имитируется.

Переместите указатель в рабочее окно, чтобы приостановить задачу. **Resume** продолжит работу, а **Stop** завершит её. Если поле пустое, можно также дважды нажать **Esc** за одну секунду.

## Чем OpenSkydive отличается от OpenAI Skydive?

С вашего разрешения [OpenAI Skydive](https://openai.com/index/meet-skydive/) видит экран и управляет приложениями Mac. В OpenSkydive можно попробовать три задачи в браузере, изучить код макетов на SwiftUI и проект архитектуры. [OpenAI Skydive ↔ OpenSkydive](../docs/skydive.md)

| Функция | Демо в браузере | Версия для Mac |
| --- | --- | --- |
| Подсказки | Показывает кнопку в учебном окне. | В режиме подсказок помощник показывает нужную кнопку в активном окне без нажатия. |
| Ввод | Подсказки и ключевые слова на английском. | Удерживайте сочетание клавиш, чтобы говорить, или введите поправку. Речь распознаётся на Mac. |
| Управление | Приостановите правку и измените следующий шаг. | После паузы помощник проверяет окно и продолжает поддерживаемые действия. |
| Данные | Без доступа к экрану, микрофону и моделям. | Можно исключить приложения из захвата. Для визуальных запросов снимок активного окна отправляется в OpenRouter. |

## Можно ли установить OpenSkydive на Mac?

На macOS 14 и новее можно собрать [предварительную версию для Mac](../docs/mac.md) из исходного кода. Попробуйте изменить диаграмму без сети. Добавьте ключ OpenRouter, чтобы получать подсказки и корректировать действия голосом или текстом. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Конфиденциальность и аналитика](../docs/privacy.md)

## Запуск без интернета

Скачайте репозиторий с [GitHub](https://github.com/UllrAI/OpenSkydive), распакуйте архив и откройте [docs/index.html](../docs/index.html) в браузере. Сборка не нужна.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Разработка

[Код демо](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Проверки](../docs/testing.md) · [Сайт](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/ru/)

## Как помочь проекту

На вымышленном примере опишите, на каком шаге вы бы прервали задачу, какую команду дали бы и что должно остаться без изменений. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Документация](../docs/README.md)

[Apache 2.0](../LICENSE) · Независимый проект [UllrAI](https://github.com/UllrAI), не связанный с OpenAI.

Для голосового ввода на Mac попробуйте [SayKuku](https://github.com/UllrAI/SayKuku).
