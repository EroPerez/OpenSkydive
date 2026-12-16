# OpenSkydive · Mac için açık kaynaklı OpenAI Skydive alternatifi

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · **Türkçe** · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ GitHub’da OpenSkydive’a yıldız verin!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Bulutların üzerinde serbest düşüş yapan paraşütçü](../docs/assets/openskydive.webp)](https://openskydive.run/tr/)

**[NATIVE macOS · Mac önizlemesi ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Bu önizleme ad hoc imzalıdır ve Apple tarafından noter onayı almamıştır.

Grafik türünü nereden değiştireceğinizi sorun. Asistan düğmeyi göstersin, ardından grafiği değiştirmesini isteyin. OpenSkydive ile Mac’inizi sesle veya yazıyla yönlendirip işlem sırasında fikrinizi değiştirebilmeniz amaçlanıyor.

**[Demoyu dene](https://openskydive.run/tr/demo/)** · [Karşılaştırma](https://openskydive.run/tr/openai-skydive/) · [Kaynak kod](https://openskydive.run/tr/openai-skydive/#source) · [Ürün gereksinimleri](../docs/PRD.md) · [Mac arayüzü](../docs/design.md) · [Mimari](../docs/architecture.md)

İngilizce demo örnek verilerle çalışır. Hesap veya API anahtarı gerekmez. Demo ekrana ve mikrofona erişmez, yapay zekâ modeli çağırmaz ve e-posta göndermez.

## Tarayıcıda neler deneyebilirim?

- **[Grafiği düzenleyin](https://openskydive.run/tr/demo/?task=chart#workspace)** · Çizgileri sütunlara dönüştürün, ardından göstergeyi sağa alın. Sütunlar yerinde kalır.
- **[Koyu modu bulun](https://openskydive.run/tr/demo/?task=theme#workspace)** · Ayarın nerede olduğunu görün. Kendiniz tıklayın veya asistandan koyu modu açmasını isteyin.
- **[E-posta hazırlayın](https://openskydive.run/tr/demo/?task=mail#workspace)** · Çekim notlarından bir taslak oluşturun. Yalnızca buluşma saatini ve ekipman listesini bırakıp metni inceleyin.

| Grafik türü düğmesini bulun | Sütunları koruyup göstergeyi sağa taşıyın |
| --- | --- |
| ![Grafik türü düğmesini bulun](../docs/assets/guide.webp) | ![Sütunları koruyup göstergeyi sağa taşıyın](../docs/assets/chart.webp) |
| **Koyu modu bulun** | **E-posta hazırlayın** |
| ![Koyu modu bulun](../docs/assets/appearance.webp) | ![E-posta hazırlayın](../docs/assets/mail.webp) |

Kanat simgesine tıklayıp İngilizce anahtar kelimeler girin. Grafik için `bars` ardından `right`, görünüm için `dark`, e-posta için `draft` ardından `gear` yazın. Sesli giriş simüle edilir.

Duraklatmak için işaretçiyi çalışma penceresine taşıyın. Devam etmek için **Resume**, bitirmek için **Stop** düğmesine basın. Alan boşken bir saniye içinde iki kez **Esc** tuşuna da basabilirsiniz.

## OpenSkydive ile OpenAI Skydive arasındaki fark nedir?

[OpenAI Skydive](https://openai.com/index/meet-skydive/) izninizle Mac ekranını görüp uygulamaları yönetebilir. OpenSkydive projesinde tarayıcı demosunu deneyebilir, SwiftUI tasarımlarının kodunu ve mimariyi inceleyebilirsiniz. [OpenAI Skydive ↔ OpenSkydive](../docs/skydive.md)

| Özellik | Tarayıcı demosu | Mac önizlemesi |
| --- | --- | --- |
| Yardım | Örnek pencerede bir düğme gösterir. | Rehber modu etkin pencerede tıklanacak yeri gösterir, tıklamaz. |
| Giriş | Öneriler ve İngilizce anahtar kelimeler. | Konuşmak için kısayolu basılı tutun veya düzeltmenizi yazın. Ses Mac üzerinde metne dönüşür. |
| Denetim | Grafiği düzenlerken duraklatıp sonraki adımı değiştirin. | Duraklatmadan sonra desteklenen işlemlere devam etmeden önce pencereyi yeniden kontrol eder. |
| Gizlilik | Mikrofon, ekran veya model erişimi yoktur. | Uygulamaları hariç tutabilirsiniz. Görsel istekler etkin pencerenin görüntüsünü OpenRouter’a gönderir. |

## OpenSkydive’ı Mac’e yükleyebilir miyim?

macOS 14 ve üstünde [Mac önizlemesini](../docs/mac.md) kaynak koddan derleyebilirsiniz. Grafiği çevrimdışı deneyin. Sesle veya yazıyla yardım istemek ve işlemleri yönlendirmek için OpenRouter anahtarınızı ekleyin. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Gizlilik ve ziyaret istatistikleri](../docs/privacy.md)

## Çevrimdışı deneyin

[GitHub](https://github.com/UllrAI/OpenSkydive) üzerinden depoyu indirin, arşivi açın ve [docs/index.html](../docs/index.html) dosyasını tarayıcıda açın. Derleme gerekmez.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Geliştirme

[Demo kodu](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Testler](../docs/testing.md) · [Web sitesi](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/tr/)

## Katkıda bulunun

Kurgusal bir örnekle hangi adımda araya gireceğinizi, yeni komutunuzu ve hangi sonucun korunması gerektiğini anlatın. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Belgeler](../docs/README.md)

[Apache 2.0](../LICENSE) · [UllrAI](https://github.com/UllrAI) tarafından geliştirilen bağımsız bir projedir. OpenAI ile bağlantısı yoktur.

Mac’inizde sesle yazmak için [SayKuku](https://github.com/UllrAI/SayKuku)’yu deneyin.
