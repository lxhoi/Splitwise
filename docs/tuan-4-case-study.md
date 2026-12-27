# $148 này ở đâu ra?

**Case study: thiết kế lại Splitwise cho iOS**

Splitwise nói bạn nợ bao nhiêu, nhưng không cho bạn cách tự kiểm tra. Bản thiết kế lại đặt phép tính ngay cạnh con số: khi xem số dư, khi trả tiền và trước khi lưu một khoản chi.

| **Mục** | **Thông tin** |
|---|---|
| Loại dự án | Redesign, concept tự khởi xướng, không liên kết với Splitwise |
| Vai trò | Người thiết kế duy nhất, có mentor hướng dẫn |
| Thời gian | 4 tuần theo chương trình học |
| Công cụ | Figma, Mobbin, SwiftUI, Claude |
| Phạm vi | iOS; ba việc: xem số dư, thêm khoản chi, thanh toán. Giữ tên, logo và màu của Splitwise, làm mới phần còn lại của giao diện |
| Trạng thái | Có thiết kế và prototype chạy được. Chưa có người dùng thử |

## 1. Cộng cả màn hình chỉ được $90

Trên một màn hình nhóm của Splitwise, đầu trang ghi “Sam L. owes you $148.00”. Cộng mọi dòng đang hiện của tháng 11 thì chỉ ra $90.

App không sai. $58 còn lại đến từ tháng trước, nằm phía dưới. Nhưng màn hình không nói điều đó, nên người tự cộng sẽ nghĩ app tính nhầm.

Audit trên 65 flow tìm ra 11 vấn đề. Bốn vấn đề Major sau cùng một gốc: con số nằm một nơi, lý do nằm nơi khác.

| **Người dùng muốn biết** | **Splitwise hiện tại** | **Mã** |
|---|---|---|
| Vì sao tôi nợ số này? | Không có phép tính; số liệu nằm trong phần Pro | UX-01 |
| Vì sao trả người này? | Một công tắc và một video | UX-02 |
| Tôi chia thế này đúng chưa? | Phần của từng người ở màn hình khác, sau nút bấm | UX-03 |
| Tiền đã chuyển chưa? | Chỉ nói “No money has been moved” sau khi lưu | UX-04 |

## 2. Ai cần kiểm tra con số

- **Thành viên:** trả tiền hộ hoặc nợ người khác, cần tin vào con số trước khi trả.
- **Người được mời:** có tên trong khoản chi khi chưa có tài khoản.
- **Người dùng Pro:** đã có số liệu chi tiết, nhưng phải trả phí và phải tự tìm.

Dự án chưa phỏng vấn ai, nên không có persona. Ba vai trò trên lấy từ cách app phân quyền.

## 3. Bảy app khác trả lời thế nào

Tôi xem 7 app có tính năng chia tiền, đều trên 4,7 sao. Năm app có ít nhất một phần lời giải thích. Chưa thấy app nào vừa dùng số thật của nhóm, vừa chỉ ra từng khoản chi tạo nên số đó.

| **Học được** | **Từ** | **Đổi trong thiết kế** |
|---|---|---|
| Phép tính bằng số thật có ích hơn ví dụ chung | Buddy và Venmo | Phép tính nằm ngay dưới số dư |
| Câu hỏi “sao trả người này” xuất hiện lúc sắp trả | Vipps và Tricount | Chuyển lời giải thích từ cài đặt vào Settle up |
| Phần của từng người nên hiện ngay trên form | Venmo và Revolut | Đưa người trả và phần của từng người lên form |
| “Marked as paid” khác với chuyển tiền | Venmo và Revolut | Nút ghi là Record, không phải Pay now |

Từ đó dự án chỉ theo một nguyên tắc: **mọi con số về tiền phải mở ra được phép tính tạo nên nó, đúng lúc người dùng cần tin nó.**

## 4. Quyết định 1: Mỗi khoản chi là một bậc

**Vấn đề.** Số dư là lý do người dùng mở app, nhưng cũng là con số khó kiểm tra nhất (UX-01).

**Lựa chọn.** Đầu trang là một phép trừ: đã trả $114, trừ phần của mình $209, nên nợ $95. Bên dưới là Trip line: mỗi khối là số dư sau một khoản chi, có hình của khoản đó ở trên. Chọn một khoản thì khối của nó chuyển sang cam. Từng dòng trong danh sách cũng ghi số dư sau khoản đó, nên dòng trên cùng luôn khớp với đầu trang.

**Đã loại.** Look A, trình bày như một tờ sao kê. Đây từng là đề xuất đầu tiên, vì dò từng dòng dễ hơn khi nhóm có nhiều khoản. Hướng được chọn là Look B, vì các bậc cho thấy số dư lên xuống mà không phải đọc từng dòng. Điều này vẫn cần thử với người dùng.

**Cái giá.** Trip line rõ nhất với 3 đến 12 bậc. Nhóm nhiều khoản hơn phải gộp theo ngày.

## 5. Quyết định 2: Giải thích bằng chính khoản nợ của bạn

**Vấn đề.** Bạn nợ Khoa $106, nhưng app bảo trả $95. Splitwise giải thích việc gộp nợ bằng một video (UX-02).

**Lựa chọn.** Màn Settle up cộng ra kết quả bằng nợ thật: nợ Khoa $106, trừ $8 Mai nợ bạn, trừ $3 Linh nợ bạn. Hai tab ngay trên danh sách so sánh 3 lần trả với 6 lần. Bấm tab nào thì danh sách đổi theo, còn tổng của mỗi người không đổi.

Câu “This only records a payment. No money moves.” nằm ngay trên nút, thay vì hiện sau khi đã lưu (UX-04).

**Đã loại.** Bỏ hẳn việc gộp nợ. Cách này không cần giải thích, nhưng nhóm mẫu phải chuyển tiền gấp đôi số lần. Tôi cũng bỏ sơ đồ ai trả ai sau hai bản vẽ, một bản mũi tên và một bản dải tiền: nhìn rối, mà danh sách đã nói đủ.

**Cái giá.** Phải đọc nhiều hơn trước khi trả. Khoản của bạn luôn ở đầu danh sách, nên người đã tin con số bấm vào là trả được ngay.

## 6. Quyết định 3: Thấy số dư mới trước khi lưu

**Vấn đề.** Form của Splitwise chỉ ghi “Paid by you and split equally”. Mỗi người nợ bao nhiêu nằm ở màn hình khác (UX-03).

**Lựa chọn.** Số tiền, người trả và phần của từng người nằm trên một màn hình. Khối số dư phía dưới cho biết số dư sẽ đổi từ −$95 thành −$59. Nếu chia lẻ xu, app nói luôn ai nhận xu lẻ.

**Đã loại.** Đưa đủ năm cách chia thành hàng biểu tượng như bản cũ, vì biểu tượng không có tên thì phải bấm thử mới biết.

**Cái giá.** Chia theo phần trăm, theo suất và điều chỉnh có trong prototype nhưng chưa có trong bản thiết kế Figma.

## 7. Giao diện cũng kể chuyện chia tiền

**Vấn đề.** Bản giao diện đầu tiên đọc được và đủ tương phản, nhưng trông giống nhiều app tài chính khác.

**Lựa chọn.** Splitwise chia tiền, nên mỗi vật trong app cũng bị chia. Vali của chuyến đi 4 người bị cắt làm 4 mảnh. Còn nợ thì các mảnh rời nhau, trả hết thì vali khép lại. Góc cắt 30° lấy từ các mảng màu trong icon Splitwise. Logo và màu thương hiệu giữ nguyên.

| **Học được** | **Từ** | **Áp dụng** |
|---|---|---|
| Màn trống có tranh lớn trên mảng màu | [Gojek](https://mobbin.com/screens/7d23e380-6b36-4ce9-bb70-b038cf5cef53), 4,7 sao | Màn trống có hình lớn trên nền xanh nhạt |
| Bảng màu rất ít, một màu nhấn | [Coinbase](https://mobbin.com/screens/aeac3492-7cd3-4648-8819-17472a8704ca), 4,7 sao | 35 hình dùng chung năm màu |
| Số tiền rất lớn trên nền xanh kín | [Cash App](https://mobbin.com/screens/f8759514-a3c9-49df-a0d8-02439b6ad357), 4,8 sao | Khối xanh đầu trang, số 76 pt |

Ba luật giữ cho phần nhìn không lấn phần số:

- **Số tiền không dựa vào màu.** Số luôn đi cùng dấu + hoặc −, hoặc câu “You owe”, “You get back”.
- **Hình không thay chữ.** Số mảnh là số người, nhưng số người và số nợ vẫn được viết ra.
- **Nút cam dành cho việc trả nợ.** Trong ba tính năng này, chỉ Settle up, Remind và Record có màu cam. Các nút khác màu than.

**Đã loại.** Cho mỗi danh mục một màu, vì danh sách nhìn rối.

**Cái giá.** Hình chỉ cắt tới 6 mảnh, nên nhóm đông hơn không còn đếm được. Chưa thử xem người dùng có hiểu ý này không.

Nền tảng là Ant Design v6, chỉnh lại cho cảm ứng và cho số tiền. Mọi cặp màu chữ đã tính đều đạt WCAG AA.

## 8. AI làm gì, và sai ở đâu

Claude hỗ trợ audit, vẽ wireframe, dựng file Figma và viết code prototype. Tôi chọn hướng, đặt quy định và yêu cầu làm lại khi kết quả chưa đạt.

Wireframe v1 của AI có 13 lỗi. Ba lỗi đáng kể nhất:

| **AI làm** | **Vì sao sai** | **Sửa thành** |
|---|---|---|
| Phép tính ghi Linh nợ $5, cộng ra $103 | Sai đúng chỗ dự án muốn chứng minh | Linh $3: 106 − 8 − 3 = 95 |
| Nút “Pay $95.00”, rồi “Payment sent” | App không chuyển tiền | “Record $95.00”, rồi “Payment recorded” |
| Công tắc gộp nợ ở màn riêng | Lặp lại lỗi của bản cũ | Đưa vào Settle up |

Giao diện cũng không đạt ngay từ lần đầu. Tôi trả lại thẻ nhóm và icon vì mỗi icon một màu, rồi yêu cầu làm lại cả giao diện vì bản đó đúng nhưng chưa có tính cách.

## 9. Có gì trong tay, và chưa biết gì

**Đã có**

- 45 màn hình trong Figma cho ba tính năng, gồm 29 trạng thái và edge case.
- 40 component, 77 variables và 35 hình minh hoạ vẽ riêng.
- Prototype SwiftUI chạy được trên iPhone giả lập.
- Phần tính tiền có test tự động: 300 nhóm ngẫu nhiên, thanh toán theo cả hai cách, mọi người đều về 0.

**Chưa biết**

- Chưa rõ mọi người có tự hiểu “số mảnh là số người” hay không.
- Chưa có ai ngoài dự án dùng thử. Chưa thể nói bản mới dễ hiểu hơn hay giúp trả tiền sớm hơn.
- Card sorting mới có danh sách thẻ và nhóm dự kiến, nên IA vẫn là giả thuyết.
- Audit dựa trên ảnh của bản 25.10.1. App Store đã lên bản 26.12.2.

**Bước tiếp theo.** Cho 5 người đang chia tiền chung dùng cả hai bản, rồi hỏi “vì sao bạn nợ số này?”. Mục tiêu đề xuất: ít nhất 4 người giải thích đúng.

## 10. Điều tôi sẽ làm khác

- **Thử với người dùng trước khi làm đẹp.** Phần nhìn đã làm lại bốn lần, từ font, màu, icon tới cả bộ hình minh hoạ, còn câu hỏi quan trọng nhất vẫn chưa có người trả lời.
- **Kiểm tra số trong wireframe trước khi xem bố cục.** Lỗi $5 thay vì $3 của AI trông hoàn toàn hợp lý cho tới khi cộng lại.
- **Xem đủ nguồn rồi mới xếp ưu tiên.** Lần audit đầu chỉ xem 53 trên 65 flow. Xem hết thì có thêm 4 vấn đề, trong đó UX-08 lên thứ ba.

---

Splitwise và các app khác thuộc về chủ sở hữu tương ứng. Ảnh màn hình Splitwise lấy từ Mobbin, dùng để bình luận. Chuyến đi và các nhân vật là dữ liệu mẫu.
