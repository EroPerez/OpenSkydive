# OpenSkydive · Mac용 OpenAI Skydive 오픈 소스 대안

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · **한국어**<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ GitHub에서 OpenSkydive에 스타를 눌러 응원해 주세요!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · 구름 위를 활강하는 스카이다이버](../docs/assets/openskydive.webp)](https://openskydive.run/ko/)

**[NATIVE macOS · Mac 미리보기 ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
미리보기 버전은 임시 서명되었으며 Apple 공증을 받지 않았습니다.

차트 종류를 어디서 바꾸는지 물어본 다음, 직접 바꿔 달라고 해 보세요. OpenSkydive는 Mac에서 작업 화면을 보면서 말이나 글로 지시하고, 작업 도중에도 방향을 바꿀 수 있는 AI 도우미를 목표로 합니다.

**[홈페이지](https://openskydive.run/ko/)** · [브라우저에서 체험하기](https://openskydive.run/ko/demo/) · [제품 요구사항](../docs/PRD.md) · [기능 비교](https://openskydive.run/ko/openai-skydive/) · [소스 코드](https://openskydive.run/ko/openai-skydive/#source) · [Mac 화면 설계](../docs/design.md) · [시스템 구조](../docs/architecture.md)

영어로 된 체험 화면에서 예시 데이터만 사용합니다. 계정이나 API 키가 필요 없으며 화면을 읽거나 마이크를 켜거나 메일을 보내지 않습니다.

## 브라우저에서 무엇을 해 볼 수 있나요?

- **[차트 수정](https://openskydive.run/ko/demo/?task=chart#workspace)** · 막대그래프로 바꾸고 막대가 나타나면 범례를 오른쪽으로 옮겨 달라고 해 보세요. 막대는 그대로 남습니다.
- **[다크 모드 찾기](https://openskydive.run/ko/demo/?task=theme#workspace)** · 표시된 설정을 직접 누르거나 도우미에게 전환을 맡기세요.
- **[메일 초안 작성](https://openskydive.run/ko/demo/?task=mail#workspace)** · 메모에 있는 촬영 계획을 메일로 옮긴 다음 만날 시간과 준비할 장비만 남기세요.

| 차트 유형 버튼 찾기 | 막대를 남기고 범례만 오른쪽으로 이동 |
| --- | --- |
| ![차트 유형 버튼 찾기](../docs/assets/guide.webp) | ![막대를 남기고 범례만 오른쪽으로 이동](../docs/assets/chart.webp) |
| **다크 모드 찾기** | **메일 초안 작성** |
| ![다크 모드 찾기](../docs/assets/appearance.webp) | ![메일 초안 작성](../docs/assets/mail.webp) |

날개 아이콘을 눌러 영어 키워드를 입력하세요. 차트는 `bars` 다음에 `right`, 화면 설정은 `dark`, 메일은 `draft` 다음에 `gear`를 사용합니다. 음성 입력은 모의 기능이며 녹음하지 않습니다.

작업 창으로 포인터를 옮기면 일시 정지합니다. **Resume**으로 계속하고 **Stop**으로 종료하세요. 입력란이 비어 있으면 1초 안에 **Esc**를 두 번 눌러도 멈춥니다.

## OpenAI Skydive와 무엇이 다른가요?

[OpenAI Skydive](https://openai.com/index/meet-skydive/)는 사용자의 허락을 받아 Mac 화면을 보고 앱을 조작합니다. OpenSkydive는 브라우저 프로토타입과 SwiftUI 화면 코드, 시스템 설계를 공개해 각 동작의 처리 과정을 살펴볼 수 있습니다. [기능 비교](../docs/skydive.md)

| 기능 | 현재 브라우저 버전 | Mac 미리보기 |
| --- | --- | --- |
| 화면 안내 | 예시 버튼 표시 | 안내 모드에서는 현재 창에서 누를 곳만 표시합니다. |
| 입력 | 영어 선택지와 키워드 | 단축키를 누른 채 말하거나 텍스트로 수정하세요. 음성은 Mac에서 텍스트로 변환됩니다. |
| 앱 조작 | 예시 데이터 변경 | 일시 정지 후 창을 다시 확인하고 지원되는 작업을 이어갑니다. |
| 개인정보 | 모델 호출 없음 | 캡처에서 앱을 제외할 수 있습니다. 화면 관련 요청은 현재 창의 이미지를 OpenRouter에 전송합니다. |

## Mac에 설치할 수 있나요?

macOS 14 이상에서 [Mac 미리 보기 버전](../docs/mac.md)을 소스에서 빌드할 수 있습니다. 오프라인으로 차트 편집을 연습한 다음 OpenRouter 키를 설정하면 음성이나 텍스트로 화면 안내와 작업을 요청할 수 있습니다. [SayKuku → OpenSkydive](../docs/saykuku.md) · [개인정보 및 방문 통계](../docs/privacy.md)

## 오프라인에서 실행하려면 어떻게 하나요?

[GitHub](https://github.com/UllrAI/OpenSkydive) 저장소를 내려받아 압축을 풀고 브라우저에서 [docs/index.html](../docs/index.html) 파일을 여세요. 빌드할 필요가 없습니다.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## 개발 자료

[데모 코드](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [검증 절차](../docs/testing.md) · [웹사이트 개발](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/ko/)

## 기여하기

가상의 예를 들어 어느 단계에서 지시를 바꾸고 어떤 결과를 유지해야 하는지 알려 주세요. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [문서](../docs/README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive · 앱 아이콘">
</picture>

[Apache 2.0](../LICENSE) · [UllrAI](https://github.com/UllrAI)의 독립 프로젝트이며 OpenAI와 제휴 관계가 없습니다.

Mac에서 음성으로 입력하려면 [SayKuku](https://github.com/UllrAI/SayKuku)를 사용해 보세요.
