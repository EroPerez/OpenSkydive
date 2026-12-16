# OpenSkydive · Alternatif OpenAI Skydive sumber terbuka untuk Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
**Bahasa Indonesia** · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Beri OpenSkydive bintang di GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Penerjun payung di atas awan](../docs/assets/openskydive.webp)](https://openskydive.run/id/)

**[NATIVE macOS · Pratinjau Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Versi ini menggunakan tanda tangan ad hoc dan belum dinotarisasi oleh Apple.

Di mana tombol untuk mengubah jenis grafik? Minta asisten menunjukkannya, lalu ubah grafik dan koreksi langkah berikutnya. OpenSkydive dirancang agar Anda dapat mengarahkan Mac dengan suara atau teks.

**[Coba demo](https://openskydive.run/id/demo/)** · [Perbandingan](https://openskydive.run/id/openai-skydive/) · [Kode sumber](https://openskydive.run/id/openai-skydive/#source) · [Persyaratan produk](../docs/PRD.md) · [Desain aplikasi Mac](../docs/design.md) · [Arsitektur](../docs/architecture.md)

Demo berbahasa Inggris ini memakai data contoh tanpa akun atau kunci API. Demo tidak mengakses layar, mikrofon, atau model AI dan tidak mengirim email.

## Apa yang bisa dicoba di peramban?

- **[Edit grafik](https://openskydive.run/id/demo/?task=chart#workspace)** · Ubah grafik garis menjadi grafik batang, lalu pindahkan legenda ke kanan. Batangnya tetap ada.
- **[Cari mode gelap](https://openskydive.run/id/demo/?task=theme#workspace)** · Lihat letak pengaturannya, lalu klik sendiri atau minta asisten mengaktifkannya.
- **[Tulis draf email](https://openskydive.run/id/demo/?task=mail#workspace)** · Buat draf dari catatan pemotretan. Sisakan waktu dan daftar peralatan, lalu periksa hasilnya.

| Temukan tombol jenis grafik | Pertahankan batang dan pindahkan legenda ke kanan |
| --- | --- |
| ![Temukan tombol jenis grafik](../docs/assets/guide.webp) | ![Pertahankan batang dan pindahkan legenda ke kanan](../docs/assets/chart.webp) |
| **Cari mode gelap** | **Tulis draf email** |
| ![Cari mode gelap](../docs/assets/appearance.webp) | ![Tulis draf email](../docs/assets/mail.webp) |

Klik ikon sayap dan masukkan kata kunci bahasa Inggris. Coba `bars` lalu `right` untuk grafik, `dark` untuk tampilan, atau `draft` lalu `gear` untuk email. Masukan suara hanya simulasi.

Arahkan penunjuk ke jendela kerja untuk menjeda tugas. Pilih **Resume** untuk melanjutkan atau **Stop** untuk berhenti. Saat kolom kosong, Anda juga bisa menekan **Esc** dua kali dalam satu detik.

## Apa bedanya dengan OpenAI Skydive?

Dengan izin Anda, [OpenAI Skydive](https://openai.com/index/meet-skydive/) dapat melihat layar dan mengoperasikan aplikasi Mac. OpenSkydive menyediakan demo di peramban, kode desain SwiftUI, dan rancangan arsitektur yang bisa Anda pelajari. [OpenAI Skydive ↔ OpenSkydive](../docs/skydive.md)

| Fitur | Demo di peramban | Pratinjau Mac |
| --- | --- | --- |
| Panduan | Menunjukkan tombol di jendela contoh. | Mode panduan menunjukkan tombol di jendela aktif tanpa mengekliknya. |
| Masukan | Saran atau kata kunci bahasa Inggris. | Tahan pintasan untuk berbicara atau ketik koreksi. Suara ditranskripsikan di Mac. |
| Kendali | Jeda pengeditan dan ubah langkah berikutnya. | Setelah jeda, aplikasi memeriksa kembali jendela sebelum melanjutkan tindakan yang didukung. |
| Privasi | Tanpa mikrofon, akses layar, atau panggilan model. | Anda dapat mengecualikan aplikasi. Permintaan visual mengirim gambar jendela aktif ke OpenRouter. |

## Apakah OpenSkydive sudah bisa diinstal di Mac?

Di macOS 14 atau lebih baru, Anda dapat mengompilasi [versi pratinjau Mac](../docs/mac.md). Coba grafik secara luring, lalu tambahkan kunci OpenRouter untuk meminta panduan dan mengoreksi tindakan lewat suara atau teks. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Privasi dan analitik](../docs/privacy.md)

## Coba tanpa internet

Unduh repositori dari [GitHub](https://github.com/UllrAI/OpenSkydive), ekstrak isinya, lalu buka [docs/index.html](../docs/index.html) di peramban. Anda tidak perlu melakukan kompilasi.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Pengembangan

[Kode demo](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Pengujian](../docs/testing.md) · [Situs web](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/id/)

## Cara berkontribusi

Gunakan contoh rekaan. Jelaskan kapan Anda akan menyela tugas, apa yang akan Anda ubah, dan bagian mana yang harus dipertahankan. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Dokumentasi](../docs/README.md)

[Apache 2.0](../LICENSE) · Proyek independen dari [UllrAI](https://github.com/UllrAI) yang tidak berafiliasi dengan OpenAI.

Untuk mengetik dengan suara di Mac, coba [SayKuku](https://github.com/UllrAI/SayKuku).
