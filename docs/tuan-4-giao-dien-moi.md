# Tuần 4: Giao diện mới, “Cắt ra, khép lại”

> Từ 28/12/2026 phần nhìn được thay bằng [giao diện bản 3](tuan-4-giao-dien-ban-3.md). Ý cắt theo số người, font và mục 6 (ai trả ai) vẫn còn dùng. Tài liệu này giữ lại để kể quá trình.

Ngày làm: 27/12/2026. Hoi yêu cầu giao diện mới có tính cách và khác biệt hơn, nhiều hình minh hoạ hơn, học từ Gojek, Coinbase, Cash App và các app cùng vibe trên Mobbin. Chỉ giữ logo và màu thương hiệu của Splitwise. Hướng này thay font, hình khối, thẻ và icon của Look B; các tính năng và phép tính giữ nguyên.

## 1. Ý tưởng

Splitwise chia tiền, nên mỗi vật trong app cũng bị chia. Vali của chuyến đi 4 người bị cắt làm 4, ngôi nhà của 3 người bị cắt làm 3. Còn nợ thì các mảnh còn rời nhau. Trả hết thì vật khép lại nguyên vẹn.

- **Góc cắt 30°** lấy từ các mảng màu trong icon Splitwise. Bóng khối của mọi hình cũng đổ theo góc này.
- **Hình minh hoạ mang thông tin:** số mảnh là số người (tối đa 6), khe hở là còn nợ. Chữ và số vẫn nói đủ, nên không ai phải đoán từ hình.

## 2. Học từ app nào

Điểm lấy từ trang App Store, bản lưu gần nhất đọc được.

| App | Điểm | Quốc gia, ngày | Màn đã xem | Học được | Áp dụng |
| --- | --- | --- | --- | --- | --- |
| [Gojek](https://apps.apple.com/id/app/id944875099) | 4,7 (1,2 triệu) | Indonesia, 22/12/2026 | [Chưa có địa chỉ](https://mobbin.com/screens/7d23e380-6b36-4ce9-bb70-b038cf5cef53), [Chưa mua gì](https://mobbin.com/screens/4d7488d2-8d00-44e2-ba2a-73fe1e958e91), [Màn chào](https://mobbin.com/screens/40212807-642f-48f7-876c-32fdf74bd9e2) | Màn trống có tranh lớn trên mảng màu, câu chữ thân thiện | Mọi màn trống có hình lớn trên nền xanh nhạt |
| [Coinbase](https://apps.apple.com/us/app/coinbase-buy-crypto-stocks/id886427730) | 4,7 (1,8 triệu) | Mỹ, 24/12/2026 | [Bật thông báo](https://mobbin.com/screens/aeac3492-7cd3-4648-8819-17472a8704ca), [Chưa có lịch mua](https://mobbin.com/screens/28f76e7d-e27b-4577-8a05-cd55ae306e65), [Trang chủ](https://mobbin.com/screens/b5b68419-6d63-48d8-826c-a4e2f61cc61e) | Hình ghép từ khối hình học, bảng màu rất ít, một màu nhấn | Cả bộ hình chỉ dùng xanh, xanh nhạt, than, trắng và cam |
| [Cash App](https://apps.apple.com/us/app/cash-app/id711923939) | 4,8 (8,9 triệu) | Mỹ, 11/12/2026 | [Nhập số tiền](https://mobbin.com/screens/f8759514-a3c9-49df-a0d8-02439b6ad357), [Đưa tiền](https://mobbin.com/screens/9319f326-3cae-45f0-b89a-430aa28df478), [Chọn hình cho mục tiêu](https://mobbin.com/screens/4dc41a93-b9de-4afd-9682-067e4c8a309a) | Nền xanh kín màn, số tiền rất lớn, hình viền đậm có bóng khối, nút tối màu bo tròn | Khối xanh đầu trang, số 76 pt, nét viền và bóng khối, nút màu than, thanh tab nổi |
| [Betterment](https://apps.apple.com/us/app/betterment-invest-save-money/id393156562) | 4,8 (67 nghìn) | Mỹ, 04/12/2026 | [Trang chủ](https://mobbin.com/screens/9d9331bb-cdd3-45d3-8765-7d35e7cecb63) | Tranh nằm sau lời chào ở đầu trang chủ | Hình nằm cạnh số dư ở đầu trang |
| [YNAB](https://apps.apple.com/us/app/ynab/id1010865877) | 4,8 (62 nghìn) | Mỹ, 23/11/2026 | [Kế hoạch tháng](https://mobbin.com/screens/b0f0d4bd-7b80-4617-9a48-dd10a19a47bd) | Đồ vật hằng ngày vẽ cùng một tông xanh | 14 danh mục là đồ vật vẽ cùng một bảng màu |
| [Wise](https://apps.apple.com/us/app/wise-global-money-transfer/id612261027) | 4,6 (115 nghìn) | Mỹ, 26/11/2026 | [Đã gửi tiền](https://mobbin.com/screens/d03d7181-826c-4fc1-9910-88ce41e93010) | Trả xong thì cả màn thành một khoảnh khắc: một hình, một số lớn | Màn Payment recorded |

Hình trong app vẽ mới hoàn toàn, không lấy từ app nào ở trên.

## 3. Font

- **Bricolage Grotesque ExtraBold** cho tiêu đề, số tiền và nút. Chữ có khấc nhỏ ở góc, hợp với ý “bị cắt”.
- **Hanken Grotesk** (Regular, Medium, SemiBold) cho phần để đọc. Chữ số rộng bằng nhau nên cột tiền thẳng hàng.
- Cả hai có dấu tiếng Việt và ký hiệu $, €, £, ¥, ₫. Hanken thiếu ฿ và ₩, iOS tự thay bằng font hệ thống. Giấy phép SIL OFL.

## 4. Màu

Đo từ icon Splitwise đang dùng trong app, cộng màu cam và tím đã có.

| Vai trò | Token | Mã |
| --- | --- | --- |
| Mảng màu lớn | `field`, `mist` | #1CC29F, #ACE4D6 |
| Chữ, nét vẽ, nút chính, mục đang chọn | `ink`, `action` | #373B3F |
| Link, thanh biểu đồ, tiền được nhận trên nền trắng | `brand`, `owed` | #147965 |
| Nút Settle up | `settle` | #EC5600 |
| Tiền đang nợ trên nền trắng | `owe` | #C24400 |
| Gói Pro | `pro` | #7B46B8 |

Tương phản đã tính (WCAG 2.2): chữ than trên `field` 4,98:1, trên `mist` 7,97:1; chữ trắng trên nút than 11,29:1; chữ trắng trên nút cam 3,56:1, đủ cho chữ lớn 19 pt đậm.

## 5. Bộ hình minh hoạ

35 hình vẽ bằng code trong `design/illustrations/draw.js`. Chạy `node design/illustrations/draw.js` để xuất lại vào app.

- 5 hình cho nhóm: vali, nhà, kem hai viên, bánh pizza, đồng xu.
- 1 chiếc bánh pizza tròn cho tổng số dư: mỗi mảnh là một người bạn còn nợ qua lại.
- 14 hình cho màn trống và khoảnh khắc: bốn người một chiếc bánh, đưa tiền, cụng ly, chuông, ổ khoá…
- 15 hình nhỏ cho 14 danh mục và thanh toán; dùng cả trong danh sách, biểu đồ và Trip line.
- Quy tắc vẽ: viền than dày đều, bóng khối đổ 30°, năm màu cố định, khuôn mặt đơn giản. Vì cả bộ dùng chung bảng màu, quy định “không để mỗi icon một màu” vẫn được giữ.

## 6. Ai trả ai (Settle up)

Hoi chọn cách H ngày 27/12/2026: bỏ hình, đổi bằng tab.

- Hai tab “3 payments” và “6 payments” nằm ngay trên danh sách. Bấm tab nào thì danh sách đổi theo, nên thấy ngay hai cách trả khác nhau ở đâu.
- Một danh sách duy nhất, khoản của bạn ở trên cùng. Bỏ hai tiêu đề “Your payments” và “Between others”, bỏ sơ đồ và công tắc.
- Khi hai cách có cùng số lần trả thì không hiện tab.
- Học từ [Venmo, Group summary](https://mobbin.com/screens/51f30af4-15ed-4a0e-88ab-8e2ce44482b6), 4,85 sao (15,5 triệu, Mỹ, 25/12/2026): hai tab ngay trên danh sách thành viên.

Đã thử và bỏ, theo góp ý của Hoi:

| Bản | Vì sao bỏ |
| --- | --- |
| Mũi tên đậm và nét đứt giữa bốn ảnh | Rối, không có số tiền |
| Dải tiền dày theo số tiền, học từ [Origin](https://mobbin.com/screens/7aae5ffd-d9dd-4da9-ac44-513d26e1228d) (4,6 sao, Mỹ, 14/12/2026) | Hoi thấy còn xấu; 6 dải đan nhau khó theo |
| [5 phương án có hình](../design/proposals/ai-tra-ai-5-phuong-an.png) | Hoi muốn đơn giản hơn |
| [Một mũi tên, hoặc chỉ con số](../design/proposals/ai-tra-ai-3-cach-don-gian.png) | Hoi chọn tab |

## 7. Còn lại

- Chưa thử với người dùng. Việc mọi người có hiểu “số mảnh là số người” hay không: Cần kiểm chứng.
- Figma: design system, 45 màn hình, case study và slide đã theo giao diện mới từ 27/12/2026. Bản Look B còn trong lịch sử phiên bản của file.
- Settle up hai tab đã có trong Figma: màn BL-02, BL-03, case study và slide. Component Payment map đã bỏ.
- Ảnh chụp app trong Figma: có 33 màn của giao diện mới; 174 ảnh cũ chưa chụp lại.
