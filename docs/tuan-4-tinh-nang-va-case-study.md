# Tuần 4 – Dự án Splitwise Redesign (iOS)

## Design: Hoàn thiện tính năng phức tạp và Case study

## A. Brief tuần 4

### 1. Bối cảnh

Ba tuần đầu đã có: brief, function list và UX audit trên 65 flow (tuần 1); IA đề xuất, audit 7 đối thủ, 6 insight, 3 user flow và 2 Look (tuần 2); DoD, design system, wireframe AI cho 3 flow và bản design của tính năng “Kiểm tra số dư và sửa khoản sai” (tuần 3).

Tuần 4 hoàn thiện hai tính năng phức tạp còn lại là Thêm khoản chi và Thanh toán, đóng gói quá trình thành case study và chuẩn bị bài trình bày mock interview.

### 2. Mục tiêu tuần

- Đưa F1 Thêm khoản chi và F2 Thanh toán từ wireframe sang UI, đủ edge case và trạng thái, dùng đúng design system.
- Viết case study kể được vấn đề, các quyết định, lý do và cái giá của từng quyết định.
- Có kịch bản trình bày 15 phút và câu trả lời cho các câu hỏi phản biện.

### 3. Đầu vào từ các tuần trước

| **Đầu vào** | **Từ tuần** | **Dùng cho** |
|---|---|---|
| Phân loại tính năng, business goal và user goal ([tuần 1](tuan-1-brief-function-list.md)) | 1 | Bối cảnh của case study; chọn tính năng phức tạp |
| UX audit: 11 vấn đề, UX-01 đến UX-11 | 1 | Phần vấn đề; so sánh trước và sau |
| IA đề xuất, audit đối thủ, insight và benchmarking ([tuần 2](tuan-2-define-look-feel.md)) | 2 | Lý do cho các quyết định |
| User flow F1, F2 và Look B, Trip line | 2 | Đưa wireframe sang UI |
| DoD và design system ([tuần 3](tuan-3-design-system.md)) | 3 | Dựng UI và chuẩn kiểm tra |
| Font, màu và icon mới ([font và màu](tuan-3-font-va-mau.md), [thẻ nhóm và icon](tuan-3-the-nhom-va-icon.md)) | 3 | Giao diện của mọi màn hình tuần 4 |
| Wireframe AI v2 cho F1, F2 | 3 | Đầu vào để thiết kế UI |
| Tính năng “Kiểm tra số dư và sửa khoản sai” | 3 | Phần giải pháp của case study |

Personas và User Journey Map chưa có, vì dự án chưa phỏng vấn người dùng. Case study dùng ba vai trò của tuần 1 và nói rõ điều này.

### 4. Sản phẩm đầu ra

| **Mã** | **Sản phẩm** | **Mô tả** | **Mục liên quan** |
|---|---|---|---|
| D4-01 | Thiết kế các tính năng phức tạp | 29 màn hình: 13 màn cho Thêm khoản chi, 16 màn cho Thanh toán; 14 component mới | B.1, C.1 |
| D4-02 | Case study | Bản dựng trong Figma và bản chữ [tuan-4-case-study.md](tuan-4-case-study.md) | B.2, C.2 |
| D4-03 | Bài trình bày mock interview | 12 slide trong Figma và [kịch bản 15 phút kèm hỏi đáp](tuan-4-kich-ban-trinh-bay.md). Chưa tập và chưa mock interview | B.3, C.3 |

### 5. Phạm vi và ràng buộc

- Nền tảng và kích thước màn hình: iOS, 393 × 852 pt.
- Ngôn ngữ giao diện: tiếng Anh; ngày dạng “Nov 14”, tiền dạng $1,234.50.
- Chỉ làm mới giao diện, giữ tên, icon và màu gốc của Splitwise. Case study ghi rõ đây là concept, không liên kết với Splitwise.
- Màn hình mới dùng component của design system. Component phát sinh được thêm vào design system.
- Case study chỉ nêu việc đã làm. Chưa có người dùng thử, nên không nêu kết quả kinh doanh hay mức cải thiện.
- Lịch Buổi A và Buổi B với mentor: Cần kiểm chứng.

## B. Task list

Cột Trạng thái ghi đúng tình hình ngày 26/12/2026.

### 1. Hoàn thiện thiết kế các tính năng phức tạp

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| UF-01 | Đưa design system về giao diện mới | Font, 20 màu gốc và 40 màu theo vai trò lấy từ app Splitwise, icon một màu, ảnh chân dung; 16 màn của tuần 3 đổi theo | Mentee | Xong |
| UF-02 | UI Thêm khoản chi | 5 màn happy path, 8 trạng thái và edge case | Mentee | Xong |
| UF-03 | UI Thanh toán | 6 màn happy path, 10 trạng thái và edge case | Mentee | Xong |
| UF-04 | Bổ sung component | 14 component, thêm vào mục 2 của tuần 3 | Mentee | Xong |
| UF-05 | Tự kiểm tra | Checklist mục C.4 | Mentee | Xong |
| UF-06 | Review thiết kế | Tính nhất quán, logic, dùng đúng design system | Mentor | Chờ mentor |

**Tính năng cần hoàn thiện**

| **Tính năng** | **Mã chức năng** | **Edge case và trạng thái đã thiết kế** |
|---|---|---|
| Thêm khoản chi (F1) | EX-01 đến EX-05, EX-13 | Số tiền không hợp lệ, chưa chọn ai, chia lẻ xu, các phần chưa khớp, người chưa có tài khoản, đang lưu, lưu lỗi, mất mạng |
| Thanh toán (F2) | BL-01 đến BL-07 | Phải trả nhiều người, trả một phần, trả nhiều hơn số nợ, nợ cả trong và ngoài nhóm, hai người cùng ghi, có khoản mới khi đang xem, mình là người được nợ, mất mạng, chưa nhận được tiền, không còn gì để trả |

### 2. Xây dựng case study

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| CS-01 | Hướng dẫn cấu trúc và cách kể | Bối cảnh, vấn đề, quá trình, kết quả, bài học | Mentor | Dùng gợi ý trong template |
| CS-02 | Chọn nội dung | Một nguyên tắc và ba quyết định; bỏ phần đăng nhập, cài đặt và danh sách đầy đủ của tuần 1, 2 | Mentee | Xong |
| CS-03 | Viết nội dung | Mỗi quyết định có vấn đề, lựa chọn, phương án đã loại và cái giá | Mentee | Xong |
| CS-04 | Chuẩn bị hình ảnh | 3 cặp trước và sau, sơ đồ hai cách trả, màn hình chính, design system chọn lọc | Mentee | Xong |
| CS-05 | Dựng case study | Khung 1440 trong Figma, dùng màu và component của dự án | Mentee | Xong |
| CS-06 | Tự kiểm tra | Checklist mục C.5 | Mentee | Xong |
| CS-07 | Review case study | Mạch kể, tính trung thực, cách nêu quyết định | Mentor | Chờ mentor |

### 3. Mock interview trình bày case study

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| MI-01 | Hướng dẫn cách trình bày | Mở bài, dẫn theo quyết định, xử lý câu hỏi | Mentor | Chờ buổi hướng dẫn |
| MI-02 | Soạn kịch bản | 11 phút nói và 4 phút hỏi đáp | Mentee | Xong bản nháp |
| MI-03 | Tập trình bày | Tập một mình, bấm giờ, ghi lại chỗ vấp | Mentee | **Chưa làm** |
| MI-04 | Mock interview | Trình bày 15 phút, mentor đóng vai người phỏng vấn | Mentee, Mentor | **Chưa làm** |
| MI-05 | Góp ý | Cách kể, nội dung, cách trả lời | Mentor | **Chưa làm** |
| MI-06 | Chỉnh lại theo góp ý | Case study và bài trình bày | Mentee | **Chưa làm** |

**Loại case của dự án này: Redesign**

| **Tiêu chí** | **Case redesign** | **Áp dụng trong dự án** |
|---|---|---|
| Điểm xuất phát | Đã có sản phẩm | Splitwise iOS 25.10.1, xem qua 65 flow trên Mobbin |
| Định nghĩa vấn đề | Cái cũ hỏng ở đâu, vì sao | 11 vấn đề có bằng chứng; bốn vấn đề chính là UX-01 đến UX-04 |
| Research | Audit, dữ liệu sử dụng, phản hồi | Có audit và 7 đối thủ. Không có dữ liệu sử dụng hay phản hồi người dùng |
| Ràng buộc | Thói quen cũ, công nghệ, stakeholder | Giữ 4 tab, giữ việc app chỉ ghi nhận, không chuyển tiền |
| Quyết định chính | Giữ gì, bỏ gì, đổi gì | Mục C.2 |
| Bằng chứng thành công | So với mốc cũ | Có so sánh màn hình trước và sau. Chưa có chỉ số |

## C. Kết quả tuần 4

### 1. D4-01: Hai tính năng phức tạp

**Thêm khoản chi, happy path**

| **Màn hình** | **Mã** | **Giải quyết** |
|---|---|---|
| 1. Mở form | EX-01 | UX-03: số tiền, người trả và người chia ở cùng một màn hình |
| 2. Chia đều, thấy kết quả | EX-02, EX-04 | Thấy phần từng người và số dư −$95 thành −$59 trước khi lưu |
| 3. Đổi người trả | EX-03 | Chọn xong quay lại form; có lối cho khoản do nhiều người trả |
| 4. Chia theo số tiền | EX-05 | Cách chia có tên bằng chữ, báo khi đã cộng đủ |
| 5. Đã lưu | EX-13 | Trip line có thêm một bậc, Undo trong 6 giây |

**Thêm khoản chi, trạng thái và edge case**

| **Màn hình** | **Cách xử lý** |
|---|---|
| Số tiền không hợp lệ | Lỗi ngay dưới ô, kèm ví dụ đúng |
| Chưa chọn ai | “Choose who shares this expense.”, khóa nút lưu |
| Chia lẻ xu | $10 chia ba: 3.34, 3.33, 3.33; người trả nhận phần lẻ và được báo trước |
| Các phần chưa khớp | “$4.00 left to split.”, khóa nút |
| Có người chưa có tài khoản | Vẫn chia được, nói rõ khi nào người đó thấy khoản này |
| Đang lưu | Nút có vòng quay, bấm thêm không tạo khoản thứ hai |
| Lưu bị lỗi | Giữ nguyên mọi thứ đã nhập, nút Try again |
| Mất mạng | Lưu trên máy, nhãn “Waiting to sync” |

**Thanh toán, happy path**

| **Màn hình** | **Mã** | **Giải quyết** |
|---|---|---|
| 1. Trả ai, vì sao | BL-01, BL-02 | UX-02: −$106 + $8 + $3 = −$95, mỗi dòng có khoản chi đứng sau |
| 2. So sánh hai cách trả | BL-03 | UX-02: 3 lần chuyển so với 6 lần, tổng của mỗi người không đổi |
| 3. Ghi nhận | BL-04 | UX-04: câu “This records a payment” nằm trên nút |
| 4. Đã ghi | BL-05 | Chữ recorded, có Undo |
| 5. Khoa kiểm tra tiền | BL-07 | Người nhận báo được là chưa nhận tiền |
| So sánh: nợ gốc | BL-03 | Cùng tổng $95 dù phải trả $106 trước |

**Thanh toán, trạng thái và edge case**

| **Màn hình** | **Cách xử lý** |
|---|---|
| Phải trả nhiều người | Chọn từng khoản, mỗi lần ghi một người |
| Trả một phần | Trả $50, thấy còn $45 |
| Trả nhiều hơn số nợ | Vẫn cho ghi, nói rõ Khoa sẽ nợ lại $5 |
| Nợ cả trong và ngoài nhóm | $200 − $20 = $180, ghi thành một dòng (UX-08) |
| Hai người cùng ghi | Hỏi có phải cùng một lần trả không; nút an toàn nằm trên |
| Có khoản mới khi đang xem | Báo số đổi từ $95 thành $100 và vì sao, trước khi cho bấm |
| Mình là người được nợ | Không có nút trả; có Remind và Record received (UX-10) |
| Ghi khi mất mạng | Lưu trên máy, nói rõ người nhận chưa thấy |
| Chưa nhận được tiền | Nói số dư sẽ quay lại bao nhiêu trước khi xóa |
| Không còn gì để trả | Không hiện nút trả tiền |

Hai trường hợp “có khoản mới khi đang xem” và “mình là người được nợ” là phần tuần 3 để lại.

**Component mới**

| **Nhóm** | **Component** |
|---|---|
| Thêm khoản chi | Amount card, Share chip, Balance preview, Person amount, Nav row, Tag |
| Thanh toán | Amount line, Pay card, Payment map, Toggle row, Receipt card, Dialog |
| Dùng chung | Icon tile, Group card |

**Khác với prototype.** Figma và prototype SwiftUI dùng cùng font, màu và icon, nhưng chưa giống nhau hoàn toàn:

| **Chỗ khác** | **Figma** | **Prototype** |
|---|---|---|
| Có khoản mới khi đang xem Settle up | Có cảnh báo | Chưa có |
| Nút trả nợ ở màn nhóm | Có số tiền: “Settle $95.00” | “Settle up”; số tiền hiện ở nút Record |
| Câu nhắc app không chuyển tiền | “This records a payment. Send the money first, by bank or in cash.” | “This only records a payment. No money moves.” |
| So sánh hai cách trả | Màn riêng “Who pays whom” | Sơ đồ và công tắc nằm ngay ở Settle up |

### 2. D4-02: Case study

- **Câu lập luận:** Splitwise tính đúng nhưng không cho người dùng tự kiểm tra, nên bản mới buộc mọi con số về tiền phải mở ra được phép tính tạo nên nó.
- **Mạch kể:** một nguyên tắc và ba quyết định.
- **Đã bỏ:** đăng nhập, cài đặt, bảng 68 thẻ, bảng benchmarking đầy đủ, bộ component đầy đủ.

Bản chữ nằm ở [tuan-4-case-study.md](tuan-4-case-study.md).

### 3. D4-03: Bài trình bày

| **Phần** | **Thời lượng** | **Slide** |
|---|---|---|
| Mở đầu | 1 phút | 1, 2 |
| Bối cảnh và vấn đề | 2 phút | 3, 4 |
| Quá trình khám phá | 3 phút | 5, 6, 7 |
| Giải pháp thiết kế | 4 phút | 8, 9, 10, 11 |
| Kết quả và bài học | 1 phút | 12 |
| Hỏi đáp | 4 phút | 9 câu đã chuẩn bị |

Lời nói cho từng slide và phần hỏi đáp nằm ở [tuan-4-kich-ban-trinh-bay.md](tuan-4-kich-ban-trinh-bay.md).

### 4. Checklist hoàn thiện tính năng phức tạp

| **Tiêu chí** | **Kết quả** | **Ghi chú** |
|---|---|---|
| UI bám đúng wireframe đã chỉnh, user flow và Sitemap | Đạt | Đủ 14 màn của wireframe v2 cho F1, F2 |
| Dùng component và styles từ design system | Đạt | Màu, chữ và khoảng cách lấy từ variables và styles |
| Hiển thị đúng theo phân quyền | Đạt | Có góc nhìn của người nợ, người nhận và người được mời |
| Các edge case đã nêu trong flow đều được thiết kế | Đạt | Thêm 5 trường hợp ngoài flow: đang lưu, lưu lỗi, trả nhiều hơn số nợ, ghi thanh toán khi mất mạng, không còn gì để trả |
| Nội dung tiếng Anh, dữ liệu hợp lý, ngày “Nov 14” | Đạt | Số tiền cộng khớp với phần tính tiền của prototype |
| Khung 393 × 852 pt, dùng Auto Layout | Đạt | Riêng Payment map đặt vị trí tự do vì là sơ đồ |
| Đáp ứng DoD; component phát sinh đã thêm vào design system | Có vấn đề | Đã thêm component. DoD còn thiếu review của mentor |

### 5. Checklist case study

| **Tiêu chí** | **Kết quả** | **Ghi chú** |
|---|---|---|
| Đủ mạch: bối cảnh, vấn đề, quá trình, kết quả, bài học | Đạt | |
| Mỗi quyết định nêu vấn đề, lựa chọn và lý do | Đạt | Có thêm phương án đã loại và cái giá |
| Mọi nhận định có bằng chứng | Đạt | Link tới Mobbin hoặc tài liệu từng tuần |
| Không bịa số liệu hay kết quả | Đạt | Ghi rõ chưa có người dùng thử |
| Research và IA nêu được “học được gì và đổi gì” | Có vấn đề | IA mới là giả thuyết vì chưa chạy card sorting |
| Design system chọn lọc | Đạt | Chỉ kể ba luật về số tiền, icon và nút trả nợ |
| So sánh trước và sau ở các màn hình chính | Đạt | 3 cặp |
| Nêu rõ vai trò, cách dùng AI và chỗ đã chỉnh lại | Cần kiểm chứng | Đoạn vai trò do Claude soạn, chủ dự án cần đọc và sửa cho đúng |
| Ngắn gọn, dễ quét; hình rõ, có chú thích | Đạt | |
| Có bài học và hạn chế | Đạt | |

### 6. Checklist cuối tuần

- [x] D4-01: Hai tính năng phức tạp đã thiết kế, đủ edge case và trạng thái.
- [x] D4-02: Case study đã dựng và tự kiểm tra bằng checklist C.5.
- [ ] D4-03: Mock interview và chỉnh theo góp ý. **Chưa:** mới có slide và kịch bản.

## D. Nguồn

- Splitwise bản hiện tại: [Mobbin](https://mobbin.com/flows/61b649dd-8997-40ff-bff5-4db8e0142180), chi tiết từng vấn đề ở tài liệu tuần 1.
- Pattern dùng cho F1 và F2: [Venmo, thêm khoản chi](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888) (App Store 4,85), [Monzo, chuyển tiền](https://mobbin.com/screens/cf5a06c8-e04e-4dc0-a3aa-be22e8e8cee3) (4,86), [Public, nạp tiền](https://mobbin.com/screens/150e4735-f681-4e48-9f12-350a3842c551) (4,68), [Cash App, đã gửi tiền](https://mobbin.com/screens/e2f3dd05-7f46-45fc-801c-8492a1314a79) (4,8), [Vipps, giải thích lúc trả](https://mobbin.com/flows/91de0fd0-fc41-4b48-9b2c-a0d359f8a81b) (4,72). Quốc gia và ngày tra điểm nằm ở tài liệu tuần 2 và [tuần 3](tuan-3-hoc-giao-dien.md).
- Case study tham khảo để học cách kể: danh sách trong template tuần 4. Không sao chép bố cục hay lời văn.
