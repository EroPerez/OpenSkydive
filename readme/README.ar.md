# OpenSkydive · بديل مفتوح المصدر لتطبيق OpenAI Skydive على Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · **العربية**

<div dir="rtl">

**[⭐ ادعم OpenSkydive بنجمة على GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · مظلي يحلق فوق السحب](../docs/assets/openskydive.webp)](https://openskydive.run/ar/)

**[NATIVE macOS · نسخة Mac التجريبية ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
هذه النسخة موقعة محليًا بتوقيع ad hoc ولم تحصل على توثيق Apple.

أين أغيّر نوع الرسم البياني؟ اطلب من المساعد أن يريك الزر ثم اطلب منه إجراء التعديل. يهدف OpenSkydive إلى تمكينك من توجيه جهاز Mac بالصوت أو الكتابة وتغيير التعليمات أثناء التنفيذ.

**[جرّب الآن](https://openskydive.run/ar/demo/)** · [المقارنة](https://openskydive.run/ar/openai-skydive/) · [الشفرة المصدرية](https://openskydive.run/ar/openai-skydive/#source) · [متطلبات المنتج](../docs/PRD.md) · [تصميم تطبيق Mac](../docs/design.md) · [بنية التطبيق](../docs/architecture.md)

تستخدم التجربة واجهة إنجليزية وبيانات تجريبية دون حساب أو مفتاح API. لا تصل إلى الشاشة أو الميكروفون ولا تتصل بنموذج ذكاء اصطناعي أو ترسل بريدًا.

## ما الذي يمكنني تجربته في المتصفح؟

- **[تعديل رسم بياني](https://openskydive.run/ar/demo/?task=chart#workspace)** · حوّل الخطوط إلى أعمدة ثم انقل وسيلة الإيضاح إلى اليمين. ستبقى الأعمدة كما هي.
- **[العثور على الوضع الداكن](https://openskydive.run/ar/demo/?task=theme#workspace)** · اعرف مكان الإعداد ثم انقر عليه بنفسك أو اطلب من المساعد تفعيله.
- **[كتابة مسودة رسالة](https://openskydive.run/ar/demo/?task=mail#workspace)** · حوّل ملاحظات جلسة التصوير إلى رسالة. احتفظ بوقت اللقاء وقائمة المعدات فقط ثم راجع المسودة.

| تحديد زر نوع الرسم | الإبقاء على الأعمدة ونقل وسيلة الإيضاح إلى اليمين |
| --- | --- |
| ![تحديد زر نوع الرسم](../docs/assets/guide.webp) | ![الإبقاء على الأعمدة ونقل وسيلة الإيضاح إلى اليمين](../docs/assets/chart.webp) |
| **العثور على الوضع الداكن** | **كتابة مسودة رسالة** |
| ![العثور على الوضع الداكن](../docs/assets/appearance.webp) | ![كتابة مسودة رسالة](../docs/assets/mail.webp) |

انقر على الجناح واكتب الكلمات المفتاحية بالإنجليزية. جرّب `bars` ثم `right` للرسم و`dark` للمظهر و`draft` ثم `gear` للبريد. الإدخال الصوتي محاكاة فقط.

حرّك المؤشر داخل نافذة العمل لإيقاف المهمة مؤقتًا. اختر **Resume** للمتابعة أو **Stop** للإنهاء. عندما يكون الحقل فارغًا يمكنك أيضًا ضغط **Esc** مرتين خلال ثانية.

## ما الفرق بين OpenSkydive وOpenAI Skydive؟

يمكن لتطبيق [OpenAI Skydive](https://openai.com/index/meet-skydive/) رؤية شاشة جهاز Mac والتحكم في التطبيقات بإذنك. يتيح لك مشروع OpenSkydive تجربة ثلاث مهام في المتصفح والاطلاع على كود تصاميم SwiftUI وبنية التطبيق المقترحة. [OpenAI Skydive ↔ OpenSkydive](../docs/skydive.md)

| الميزة | تجربة المتصفح | نسخة Mac التجريبية |
| --- | --- | --- |
| الإرشاد | يشير إلى زر في نافذة تجريبية. | يشير وضع الإرشاد إلى الزر في النافذة النشطة دون النقر عليه. |
| الإدخال | اقتراحات وكلمات مفتاحية بالإنجليزية. | اضغط مطولًا على الاختصار للتحدث أو اكتب التصحيح. يتحول الصوت إلى نص على جهاز Mac. |
| التحكم | أوقف تعديل الرسم مؤقتًا وغيّر الخطوة التالية. | بعد التوقف المؤقت يتحقق المساعد من النافذة قبل متابعة الإجراءات المدعومة. |
| الخصوصية | لا وصول إلى الشاشة أو الميكروفون ولا اتصال بنموذج. | يمكنك استبعاد تطبيقات من الالتقاط. ترسل الطلبات المرئية صورة النافذة النشطة إلى OpenRouter. |

## هل يمكن تثبيت OpenSkydive على جهاز Mac؟

يمكنك [بناء النسخة التجريبية لأجهزة Mac](../docs/mac.md) من المصدر على macOS 14 أو أحدث. جرّب تعديل الرسم البياني دون اتصال، ثم أضف مفتاح OpenRouter لطلب المساعدة وتوجيه الإجراءات بالصوت أو الكتابة. [SayKuku → OpenSkydive](../docs/saykuku.md) · [الخصوصية وإحصاءات الزيارات](../docs/privacy.md)

## التجربة دون اتصال

نزّل المستودع من [GitHub](https://github.com/UllrAI/OpenSkydive) وفك الضغط ثم افتح [docs/index.html](../docs/index.html) في المتصفح. لا حاجة إلى بناء المشروع.

</div>

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

<div dir="rtl">

## التطوير

[كود التجربة](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [الاختبارات](../docs/testing.md) · [الموقع](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/ar/)

## المساهمة

استخدم بيانات خيالية واشرح في أي خطوة ستقاطع المهمة وما التعليمة الجديدة وأي جزء من النتيجة يجب أن يبقى كما هو. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [التوثيق](../docs/README.md)

[Apache 2.0](../LICENSE) · مشروع مستقل من [UllrAI](https://github.com/UllrAI) لا يتبع OpenAI.

</div>

للإملاء الصوتي على جهاز Mac، جرّب [SayKuku](https://github.com/UllrAI/SayKuku).
