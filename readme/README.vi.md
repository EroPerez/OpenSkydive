# OpenSkydive · Giải pháp mã nguồn mở thay thế OpenAI Skydive cho Mac

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · **Tiếng Việt** · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ Hãy tặng OpenSkydive một sao trên GitHub!](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive · Người nhảy dù trên biển mây](../docs/assets/openskydive.webp)](https://openskydive.run/vi/)

**[NATIVE macOS · Bản xem trước cho Mac ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
Bản này được ký ad hoc và chưa được Apple công chứng.

Nút đổi kiểu biểu đồ nằm ở đâu? Hãy nhờ trợ lý chỉ chỗ, đổi kiểu rồi sửa lệnh khi tác vụ đang chạy. OpenSkydive hướng tới việc điều khiển máy Mac bằng giọng nói hoặc văn bản.

**[Dùng thử ngay](https://openskydive.run/vi/demo/)** · [So sánh](https://openskydive.run/vi/openai-skydive/) · [Mã nguồn](https://openskydive.run/vi/openai-skydive/#source) · [Yêu cầu sản phẩm](../docs/PRD.md) · [Thiết kế ứng dụng Mac](../docs/design.md) · [Kiến trúc](../docs/architecture.md)

Bản thử bằng tiếng Anh sử dụng dữ liệu mẫu, không cần tài khoản hay khóa API. Trang không đọc màn hình, dùng micrô, gọi mô hình AI hay gửi thư.

## Có thể thử gì trên trình duyệt?

- **[Sửa biểu đồ](https://openskydive.run/vi/demo/?task=chart#workspace)** · Đổi biểu đồ đường thành biểu đồ cột, rồi chuyển chú giải sang phải. Các cột vẫn được giữ nguyên.
- **[Tìm chế độ tối](https://openskydive.run/vi/demo/?task=theme#workspace)** · Xem vị trí của tùy chọn rồi tự bấm hoặc nhờ trợ lý bật chế độ tối.
- **[Soạn email](https://openskydive.run/vi/demo/?task=mail#workspace)** · Tạo thư nháp từ ghi chú buổi chụp. Chỉ giữ giờ hẹn và danh sách thiết bị rồi đọc lại.

| Tìm nút đổi kiểu biểu đồ | Giữ các cột và chuyển chú giải sang phải |
| --- | --- |
| ![Tìm nút đổi kiểu biểu đồ](../docs/assets/guide.webp) | ![Giữ các cột và chuyển chú giải sang phải](../docs/assets/chart.webp) |
| **Tìm chế độ tối** | **Soạn email** |
| ![Tìm chế độ tối](../docs/assets/appearance.webp) | ![Soạn email](../docs/assets/mail.webp) |

Bấm biểu tượng cánh rồi nhập từ khóa tiếng Anh. Thử `bars` rồi `right` cho biểu đồ, `dark` cho giao diện hoặc `draft` rồi `gear` cho thư. Giọng nói chỉ là mô phỏng.

Di chuyển con trỏ vào cửa sổ làm việc để tạm dừng. Chọn **Resume** để tiếp tục hoặc **Stop** để kết thúc. Khi ô nhập trống, bạn cũng có thể nhấn **Esc** hai lần trong một giây.

## OpenSkydive khác OpenAI Skydive ở điểm nào?

Khi bạn cho phép, [OpenAI Skydive](https://openai.com/index/meet-skydive/) có thể xem màn hình và thao tác trong các ứng dụng trên Mac. Với OpenSkydive, bạn có thể thử ba tác vụ trên trình duyệt và xem mã nguồn giao diện SwiftUI cùng thiết kế kiến trúc. [OpenAI Skydive ↔ OpenSkydive](../docs/skydive.md)

| Tính năng | Bản thử trên web | Bản xem trước cho Mac |
| --- | --- | --- |
| Hướng dẫn | Chỉ nút trong cửa sổ mẫu. | Chế độ hướng dẫn chỉ vị trí nút trong cửa sổ hiện tại mà không nhấp. |
| Nhập lệnh | Chọn gợi ý hoặc nhập từ khóa tiếng Anh. | Giữ phím tắt để nói hoặc gõ nội dung sửa đổi. Giọng nói được chuyển thành văn bản trên máy Mac. |
| Điều khiển | Tạm dừng sửa biểu đồ để đổi bước tiếp theo. | Sau khi tạm dừng, ứng dụng kiểm tra lại cửa sổ trước khi tiếp tục các thao tác được hỗ trợ. |
| Riêng tư | Không dùng micrô, đọc màn hình hay gọi mô hình. | Bạn có thể loại trừ ứng dụng. Yêu cầu về hình ảnh sẽ gửi ảnh chụp cửa sổ hiện tại đến OpenRouter. |

## Đã có thể cài OpenSkydive trên Mac chưa?

Trên macOS 14 trở lên, bạn có thể biên dịch [bản xem trước cho Mac](../docs/mac.md). Hãy thử chỉnh biểu đồ ngoại tuyến, rồi thêm khóa OpenRouter để yêu cầu hướng dẫn và điều chỉnh thao tác bằng giọng nói hoặc văn bản. [SayKuku → OpenSkydive](../docs/saykuku.md) · [Quyền riêng tư và thống kê](../docs/privacy.md)

## Thử ngoại tuyến

Tải kho mã từ [GitHub](https://github.com/UllrAI/OpenSkydive), giải nén rồi mở [docs/index.html](../docs/index.html) bằng trình duyệt. Không cần biên dịch.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## Phát triển

[Mã bản thử](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [Kiểm thử](../docs/testing.md) · [Trang web](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/vi/)

## Đóng góp

Hãy dùng dữ liệu giả để mô tả thời điểm bạn muốn ngắt tác vụ, nội dung lệnh mới và phần kết quả cần giữ lại. [GitHub Issues](https://github.com/UllrAI/OpenSkydive/issues/new) · [Tài liệu](../docs/README.md)

[Apache 2.0](../LICENSE) · Dự án độc lập của [UllrAI](https://github.com/UllrAI), không liên kết với OpenAI.

Để nhập văn bản bằng giọng nói trên máy Mac, hãy thử [SayKuku](https://github.com/UllrAI/SayKuku).
