# Tuần 2 – Dự án Splitwise Redesign (iOS)

# Define: Định hướng giải pháp và Look & Feel

## A. Brief tuần 2

### 1. Bối cảnh

Tuần 1 đã làm rõ brief, function list và kết quả UX/UI Audit của Splitwise iOS 25.10.1. Tuần 2 chuyển từ hiểu vấn đề sang định hướng giải pháp cho Splitwise Redesign, ứng dụng iOS chia chi phí cho nhóm bạn, bạn cùng nhà và cặp đôi. Người dùng cần biết mình nợ hay được nợ bao nhiêu, hiểu con số đó từ đâu ra và trả đúng người. Việc trong tuần: sắp xếp lại thông tin, học hỏi từ thị trường, xác định flow chính và đề xuất hướng thị giác để chốt với stakeholder.

### 2. Mục tiêu tuần

- Xây dựng khung thông tin (IA và Sitemap). Tuần này có bản đề xuất và bộ thẻ card sorting; kết quả từ người tham gia thật: Cần kiểm chứng.
- Học hỏi từ thị trường qua competitor audit và benchmarking, chỉ dùng app trên 4 sao trên App Store.
- Rút insight, liên kết với pain points tuần 1 và xác định cơ hội khác biệt cho Splitwise Redesign.
- Xác định và vẽ user flow cho 3 tính năng trọng tâm.
- Chốt hướng thị giác với stakeholder qua 2 Look cho cùng một màn hình chính.

### 3. Đầu vào từ tuần 1

| **Đầu vào** | **Dùng cho** |
|---|---|
| Brief và vai trò người dùng (Thành viên, Người dùng Pro, Người được mời) | Liên hệ persona khi định hướng Look |
| Function list (68 chức năng, 9 nhóm mã từ AU đến SE) | Nguồn thẻ card sorting; chọn tính năng chính cho user flow |
| Kết quả UX/UI Audit và pain points (UX-01 đến UX-11) | Liên kết với insight; xác định cơ hội khác biệt |
| Ràng buộc thương hiệu của concept (font Archivo, #0B3B33, #0B7A63, #BF3F0C, không dùng logo Splitwise) | Ràng buộc khi thiết kế các Look. Brand guideline chính thức: Cần kiểm chứng. Cập nhật ngày 27/12/2026: dự án chỉ làm mới giao diện, giữ tên, icon và màu gốc của Splitwise, và vẫn ghi rõ đây là concept độc lập. |

### 4. Sản phẩm đầu ra

| **Mã** | **Sản phẩm** | **Mô tả** | **Mục liên quan** |
|---|---|---|---|
| D2-01 | IA và Sitemap | Bản đề xuất từ function list, kèm 68 thẻ, trong đó 36 thẻ rút gọn để chạy card sorting | B.1, C.1 |
| D2-02 | Bản Competitor audit | Audit 7 đối thủ theo cùng 8 tiêu chí | B.2, C.2 |
| D2-03 | Báo cáo Insight và Benchmarking | 1 báo cáo gộp, liên kết pain points tuần 1, nêu cơ hội khác biệt | B.3, C.3 |
| D2-04 | User flows | 3 tính năng trọng tâm, gồm happy path và edge case quan trọng nhất | B.4, C.4 |
| D2-05 | Moodboard và 2 Look | UI concept cho màn hình nhóm, kèm phân tích ưu và nhược điểm | B.5, C.5 |

### 5. Phạm vi và ràng buộc

- Nền tảng và kích thước màn hình: iOS, 393 × 852 pt.
- Ngôn ngữ giao diện và định dạng ngày tháng: tiếng Anh, ngày dạng “Nov 14”, tiền dạng $1,234.50.
- Hai Look khác nhau về layout, màu sắc, typography nhưng cùng giữ ý nghĩa màu: xanh là được nhận, cam là đang nợ, luôn kèm dấu + hoặc −.
- Nguồn tham khảo: app có điểm App Store trên 4,0, mỗi nhận định có link tới nguồn (mục E).
- Khối lượng: audit 7 đối thủ; flow cho 3 tính năng; 2 Look cho cùng 1 màn hình chính.

## B. Task list

Cột Trạng thái ghi đúng tình hình ngày 25/12/2026. “Cần người thật” là việc không thể làm thay bằng suy luận.

### 1. Card sorting để xây dựng IA và Sitemap

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| CS-01 | Chuẩn bị template | Tạo khung card sorting và khung Sitemap | Mentor | Đã có bản nháp |
| CS-02 | Lập danh sách thẻ | 68 thẻ lấy từ function list; 36 thẻ rút gọn đặt tên theo ngôn ngữ người dùng | Mentee | Xong |
| CS-03 | Chọn kiểu và người tham gia | Hybrid; 15 người gồm Thành viên, Người dùng Pro, Người được mời | Mentee | Đã đề xuất, chưa tuyển người |
| CS-04 | Chạy card sorting | Ghi nhóm, tên nhóm và ghi chú của từng người | Mentee | Mới có nhóm dự kiến; chưa chạy, cần người thật |
| CS-05 | Tổng hợp thành IA | Tính mức đồng thuận, thống nhất tên nhóm, dựng IA theo cấp | Mentee | IA mới là giả thuyết |
| CS-06 | Vẽ Sitemap | Sơ đồ cây; đánh dấu chức năng chỉ có ở gói Pro | Mentee | Xong bản đề xuất |
| CS-07 | Review IA và Sitemap | Đối chiếu với pain points tuần 1 và góp ý | Mentor | Chờ mentor |

**Nhóm thẻ ban đầu từ function list**

| **Module** | **Mã chức năng tuần 1** | **Ví dụ thẻ** |
|---|---|---|
| Bạn bè | FR-01 đến FR-07 | Xem ai đang nợ tôi; Nhắc bạn trả tiền; Chặn một người |
| Nhóm | GR-01 đến GR-08 | Xem vì sao tôi nợ số này; Xem số dư của mọi người; Ghi chú chung của nhóm |
| Khoản chi | EX-01 đến EX-14 | Thêm khoản chi; Đổi cách chia; Khôi phục khoản đã xóa |
| Hóa đơn | RC-01 đến RC-05 | Quét hóa đơn; Gán món cho từng người |
| Số dư và thanh toán | BL-01 đến BL-07 | Xem tôi phải trả ai; Gộp nợ để chuyển ít lần hơn; Ghi lại là tôi đã trả |
| Thống kê | ST-01 đến ST-06 | Xem cả nhóm đã tiêu bao nhiêu; Xuất dữ liệu; Tìm khoản chi cũ |
| Hoạt động và cài đặt | AC-01, SE-G1 đến SE-P1 | Xem ai vừa sửa khoản chi; Đổi loại tiền; Chọn thông báo muốn nhận |

Nhóm module chỉ là điểm xuất phát; kết quả card sorting có thể cho ra cấu trúc khác.

### 2. Competitor audit

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| CP-01 | Chuẩn bị template và gợi ý đối thủ | Template audit, benchmarking và danh sách đối thủ | Mentor | Xong bản nháp |
| CP-02 | Chọn đối thủ | 2 trực tiếp, 4 theo module, 1 gần với nhu cầu giải thích số dư | Mentee | Xong, chờ mentor xác nhận |
| CP-03 | Thống nhất tiêu chí | 8 tiêu chí, xem C.2 | Mentor, Mentee | Đã đề xuất |
| CP-04 | Audit từng đối thủ | Ảnh có chú thích, link nguồn và bước tái hiện | Mentee | Xong trên ảnh, chưa thao tác app thật |
| CP-05 | Review audit | Kiểm tra độ đầy đủ và bằng chứng | Mentor | Chờ mentor |

**Danh sách đối thủ**

| **Nhóm** | **Ví dụ** | **Phần liên quan trong Splitwise Redesign** |
|---|---|---|
| Đối thủ trực tiếp: app chia tiền nhóm | Tricount, Settle Up | Toàn bộ: nhóm, khoản chi, số dư, đơn giản hóa nợ |
| Đối thủ theo từng module | Venmo Groups, Monzo Split, Vipps Settlement, Revolut Group Bills | Thêm khoản chi (EX), số dư (GR-04, GR-07), thanh toán (BL) |
| Sản phẩm gần: ngân sách chung | Buddy | Giải thích phép tính (GR-04, BL-02) |
| Đối thủ gián tiếp | Quỹ nhóm MoMo, bảng tính, ghi chú trong nhóm chat | Thói quen góp trước rồi tiêu, tự cộng bằng tay. Mức độ dùng thực tế: Cần kiểm chứng |

### 3. Insight summary và Benchmarking

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| BM-01 | Gom dữ liệu audit | Đưa kết quả các đối thủ vào cùng một bảng theo tiêu chí | Mentee | Xong |
| BM-02 | Rút insight | Viết theo Quan sát, Ý nghĩa, Cơ hội, kèm bằng chứng | Mentee | Xong |
| BM-03 | Xây bảng benchmarking | So sánh Splitwise, bản redesign và 7 đối thủ | Mentee | Xong |
| BM-04 | Liên kết với pain points tuần 1 | Mỗi insight gắn với ít nhất một pain point | Mentee | Xong |
| BM-05 | Xác định cơ hội khác biệt | Chọn các cơ hội đáng làm cho Splitwise Redesign | Mentee | Đề xuất 3 cơ hội |
| BM-06 | Gộp thành 1 báo cáo | Insight và benchmarking trong cùng một bản report | Mentee | Xong |
| BM-07 | Review báo cáo | Góp ý và thống nhất cơ hội đi tiếp | Mentor | Chờ mentor |

### 4. Xây dựng User flows

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| FL-01 | Chọn tính năng chính | Chọn 3 tính năng dựa trên thứ tự ưu tiên của audit | Mentee, Mentor | Đã chọn, chờ mentor |
| FL-02 | Thống nhất ký hiệu | Điểm bắt đầu, quyết định, hành động, trạng thái lỗi, điểm kết thúc | Mentor | Đã đề xuất |
| FL-03 | Vẽ happy path | Luồng thành công từ đầu đến cuối | Mentee | Xong |
| FL-04 | Bổ sung edge case | Các trường hợp lỗi và bất thường quan trọng nhất | Mentee | Xong |
| FL-05 | Review flow | Kiểm tra tính đầy đủ và đối chiếu với IA | Mentor | Chờ mentor |

**Tính năng cho user flow**

| **Flow** | **Mã chức năng** | **Vì sao chọn** | **Edge case** |
|---|---|---|---|
| F1. Thêm khoản chi | EX-01 đến EX-05, EX-13 | Việc lặp lại nhiều nhất; dữ liệu sai ở đây làm sai mọi số dư | Tổng các phần không khớp, chia lẻ xu, mất mạng, người chưa có tài khoản |
| F2. Thanh toán | BL-01 đến BL-06 | Có tiền thật, nhiều người liên quan, 4 pain point tập trung ở đây | Nợ cả trong và ngoài nhóm, trả một phần, hai người cùng ghi |
| F3. Kiểm tra số dư và sửa khoản sai | GR-04 đến GR-06, EX-10 đến EX-12 | Giải quyết pain point số 1 (UX-01) | Khoản cũ hơn khoảng đang xem, khoản đã xóa, khoản do người khác tạo |

### 5. Xây dựng Look & Feel

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| LK-01 | Chọn màn hình chính | Màn hình nhóm (GR-04, GR-05) vì đây là nơi có pain point số 1 | Mentee, Mentor | Đã chọn, chờ mentor |
| LK-02 | Tổng hợp business goal và persona | Làm cơ sở cho định hướng thị giác | Mentee | Xong, persona là giả định |
| LK-03 | Xây moodboard | Từ khóa thị giác, màu sắc, hình ảnh tham chiếu | Mentee | Xong |
| LK-04 | Thiết kế Look A | “Statement”, 393 × 852 pt | Mentee | Xong |
| LK-05 | Thiết kế Look B | “Trip line”, cùng màn hình và nội dung | Mentee | Xong |
| LK-06 | Phân tích ưu và nhược điểm | So sánh hai Look theo cùng tiêu chí | Mentee | Xong |
| LK-07 | Trình bày và chốt hướng | Review với stakeholder, ghi lại quyết định | Mentor, Mentee | Đã chọn Look B, ngày 25/12/2026 |

## C. Kết quả tuần 2

### 1. D2-01: IA và Sitemap

**Cách làm:** danh sách đầy đủ có 68 thẻ, mỗi chức năng một thẻ (CS-02). Mỗi người chỉ xếp 36 thẻ rút gọn, in đậm trong bảng dưới. Card sorting kiểu hybrid: có sẵn 8 tên nhóm và người tham gia được thêm nhóm mới. Tuyển 15 người theo [khuyến nghị của Nielsen Norman Group](https://www.nngroup.com/articles/card-sorting-how-many-users-to-test/): 10 Thành viên, 3 Người dùng Pro, 2 người chưa có tài khoản. Mỗi buổi khoảng 30 phút.

**Cách tính đồng thuận:** với mỗi thẻ, lấy số người đặt vào nhóm được chọn nhiều nhất chia cho tổng số người. Từ 60% thì chốt; 40–59% thì xem ghi chú và bàn lại; dưới 40% thì đổi tên thẻ và thử lại. Ba ngưỡng này do dự án đặt.

**Nhóm dự kiến của 68 thẻ (CS-04)**

Đây là cách dự án tự xếp để làm mốc so sánh, chưa phải kết quả từ người tham gia.

| **Nhóm dự kiến** | **Số thẻ** | **Thẻ (mã chức năng)** |
|---|---|---|
| Nhóm | 13 | Xem danh sách nhóm (GR-01) · **Tạo nhóm mới (GR-02)** · **Xem tôi đang nợ hay được nợ (GR-04)** · **Xem vì sao tôi nợ số này (GR-05)** · Mở nhanh cách chia (GR-06) · **Xem số dư của mọi người (GR-07)** · **Mời người vào nhóm (GR-03)** · Quản lý thành viên (SE-G2) · **Ghi chú chung của nhóm (GR-08)** · Sửa thông tin nhóm (SE-G1) · Nhắc thanh toán định kỳ (SE-G5) · Cảnh báo số dư (SE-G6) · **Rời nhóm (SE-G7)** |
| Khoản chi | 20 | **Thêm khoản chi (EX-01)** · Xem số dư trước và sau (EX-02) · **Chọn ai đã trả (EX-03)** · Chia đều (EX-04) · **Đổi cách chia (EX-05)** · **Chia theo phần trăm (EX-06)** · **Đặt khoản lặp lại hằng tháng (EX-07)** · Chọn nhóm, danh mục, ghi chú (EX-08) · Đổi tiền tệ của khoản chi (EX-09) · Cách chia mặc định (SE-G4) · Hoàn tác vừa lưu (EX-13) · **Quét hóa đơn (RC-01)** · Kiểm tra từng món (RC-02) · Thêm khoản điều chỉnh (RC-03) · **Gán món cho từng người (RC-04)** · Nhập giao dịch từ ngân hàng, thẻ (RC-05) · Xem chi tiết khoản chi (EX-10) · **Sửa khoản chi (EX-11)** · **Khôi phục khoản đã xóa (EX-12)** · **Bình luận về một khoản (EX-14)** |
| Thanh toán | 8 | **Xem tôi phải trả ai (BL-01)** · **Xem vì sao phải trả người này (BL-02)** · **Gộp nợ để chuyển ít lần hơn (BL-03)** · Bật/tắt đơn giản hóa nợ (SE-G3) · **Trả một phần (BL-06)** · **Ghi lại là tôi đã trả (BL-04)** · Hoàn tác thanh toán vừa ghi (BL-05) · Xem, sửa, xóa lần thanh toán (BL-07) |
| Tổng kết | 6 | **Xem cả nhóm đã tiêu bao nhiêu (ST-01)** · Xem số liệu bổ sung (ST-02) · **Xem biểu đồ chi tiêu (ST-03)** · **Tìm khoản chi cũ (ST-04)** · **Xuất dữ liệu (ST-05)** · **Quy đổi về một loại tiền (ST-06)** |
| Bạn bè | 7 | **Xem ai đang nợ tôi (FR-01)** · Lọc bạn bè (FR-04) · Thêm bạn (FR-02) · Thêm bạn bằng mã QR (FR-03) · **Xem số dư với một người (FR-05)** · **Nhắc bạn trả tiền (FR-06)** · **Chặn một người (FR-07)** |
| Hoạt động | 2 | **Xem ai vừa sửa gì (AC-01)** · Mở từ nhật ký (AC-02) |
| Tài khoản | 7 | **Sửa hồ sơ (SE-A1)** · Quyền riêng tư (SE-A2) · Đóng tài khoản (SE-A3) · **Chọn thông báo muốn nhận (SE-N1)** · **Khóa app bằng Face ID (SE-S1)** · **Đổi hoặc hủy gói Pro (SE-P1)** · Đăng xuất (AU-06) |
| Truy cập | 5 | Đăng ký tài khoản (AU-01) · Chọn tiền tệ mặc định (AU-02) · Giới thiệu sau đăng ký (AU-03) · Đăng nhập (AU-04) · Quên mật khẩu (AU-05) |

**IA đề xuất** giữ 4 tab vì chưa có dữ liệu để đổi, và sửa ba chỗ sau. Đây là giả thuyết, card sorting sẽ xác nhận hoặc bác bỏ.

| **Mã** | **Thay đổi** | **Lý do** | **Kiểm chứng bằng thẻ** |
|---|---|---|---|
| IA-01 | Đưa “đơn giản hóa nợ” từ cài đặt nhóm vào Settle up | Người dùng cần nó đúng lúc thắc mắc vì sao trả người này (UX-02) | BL-03 nằm cùng nhóm với BL-01 |
| IA-02 | Gộp Totals, Charts, Export thành một mục Summary trong nhóm | Ba nút cuộn ngang ở đầu nhóm hiện không có vị trí trong bản mới | ST-01, ST-03, ST-05 nằm cùng nhóm |
| IA-03 | Gộp Whiteboard, thành viên và cài đặt vào Group info | Ít dùng, không nên tranh chỗ với số dư | GR-08, GR-03, SE-G7 nằm cùng nhóm |

**Sitemap đề xuất**

```mermaid
flowchart TD
  App[Splitwise Redesign] --> G[Groups]
  App --> F[Friends]
  App --> AC[Activity]
  App --> A[Account]
  G --> GN[New group]
  G --> GD[Group]
  GD --> GE[Expenses] --> ED[Expense detail] --> EE[Edit or restore]
  GD --> EV[Everyone]
  GD --> AE[Add expense] --> RS[Scan receipt PRO]
  GD --> SU[Settle up] --> HW[How we got this] --> PM[Payment detail]
  GD --> SM[Summary] --> CH[Charts PRO]
  GD --> GI[Group info] --> GM[Members and invites]
  F --> FA[Add friend]
  F --> FD[Friend] --> SU
  AC --> ED
  A --> AP[Profile and currency]
  A --> AN[Notifications]
  A --> AS[Privacy and Face ID]
  A --> PR[Splitwise Pro]
```

Khác biệt theo quyền: Charts, Scan receipt, tìm khoản chi, quy đổi tiền và nhắc định kỳ có nhãn PRO. Người được mời thấy gì khi chưa có tài khoản: Cần kiểm chứng.

### 2. D2-02: Competitor audit

**Cách chọn:** app có tính năng chia tiền hoặc giải thích số dư, và có điểm App Store trên 4,0 ngày 25/12/2026. Để so sánh, Splitwise có 4,04 điểm tại Mỹ, thấp nhất trong nhóm app chia tiền đã xem.

**8 tiêu chí:** T1 giải thích số dư; T2 giải thích vì sao trả người này; T3 thấy phần từng người khi thêm khoản chi; T4 tên cách chia; T5 phân biệt ghi nhận và chuyển tiền; T6 người chưa có tài khoản; T7 hành động theo chiều nợ; T8 phong cách thị giác.

**Giới hạn:** Venmo, Monzo, Vipps, Revolut và Buddy xem qua ảnh trên Mobbin. Tricount và Settle Up không có trên Mobbin nên xem qua App Store và trang trợ giúp; ảnh App Store là ảnh quảng cáo, có thể khác app thật. Chưa thao tác trên app nào.

#### CP-A: Tricount (trực tiếp) — 4,88 sao

- **Nguồn:** [App Store](https://apps.apple.com/us/app/tricount/id349866256), [Tricount FAQs](https://help.tricount.com/articles/tricount-faqs).
- **Bước tái hiện:** tạo tricount, thêm khoản chi, chọn số phần từng người, mở phần số dư, xem đề xuất hoàn tiền.
- **UI pattern:** mỗi người một dòng với nút − và + để đổi số phần, số tiền hiện ngay dưới; số dư là các thanh “Olivia owes €100”.
- **Điểm mạnh:** chia theo phần rất dễ hiểu; trang FAQ nói rõ vì sao có thể phải trả cho người chưa từng trả hộ mình; nói rõ cách xử lý xu lẻ (€100 chia ba thành 33,34 và hai lần 33,33).
- **Điểm yếu:** lời giải thích nằm ở trang trợ giúp, không thấy trong app; bản hiện tại không còn xuất file trong app. Có đánh giá than phải mở từng khoản mới biết ai trả và chia thế nào.

#### CP-B: Settle Up (trực tiếp) — 4,82 sao

- **Nguồn:** [App Store](https://apps.apple.com/app/id737534985).
- **Bước tái hiện:** mở nhóm, xem vòng tròn số dư, mở danh sách nợ, bật “Minimize the number of debts”.
- **UI pattern:** mỗi người là một vòng tròn, lớn nhỏ theo số tiền; dòng đầu nói ai nên trả lần tới (“Johnny should pay”); công tắc gộp nợ nằm ngay trên danh sách nợ.
- **Điểm mạnh:** trả lời được câu “lần này ai trả”; form ghi người trả và từng người chia trên một màn hình.
- **Điểm yếu:** công tắc không nói kết quả đổi thế nào; vòng tròn đẹp nhưng khó so sánh số gần nhau. Ảnh hóa đơn, biểu đồ và khoản lặp lại nằm trong gói Premium.

#### CP-C: Venmo Groups (theo module) — 4,85 sao

- **Nguồn:** [Adding an expense](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888), [Group summary](https://mobbin.com/flows/1466c800-39ec-49ae-8d18-ef024b9a908c), [How do we do math](https://mobbin.com/flows/b3e24e76-7ee6-4e97-bf6c-331e3af489d1).
- **Bước tái hiện:** mở nhóm, bấm “How we do the math” dưới số dư; mở Group summary, bấm Add an expense, nhập tổng, sửa từng phần, bấm Add expense.
- **UI pattern:** link giải thích nằm ngay dưới số dư; form một màn hình có người trả, tổng và ô số tiền từng người.
- **Điểm mạnh:** có hình minh họa gộp nợ bằng ba người và $10; nói rõ người được mời có trong khoản chi nhưng chưa trả tiền được.
- **Điểm yếu:** hình minh họa là ví dụ chung, không dùng số của nhóm mình.

#### CP-D: Monzo Split (theo module) — 4,86 sao

- **Nguồn:** [Balances](https://mobbin.com/flows/c71be1b2-24c0-4470-b64e-f13bcfa8e4ca), [Creating a running split](https://mobbin.com/flows/598bb5e7-0ead-43fc-acfb-981b3f0ee455), [Changing a split payment image](https://mobbin.com/flows/5c11b2f5-4b3c-4f24-98cc-b94a86f5d84f).
- **Bước tái hiện:** mở một Split, xem số dư mọi người ở đầu trang, bấm vào một người để xem lịch sử và hành động.
- **UI pattern:** ba thẻ người dùng cạnh nhau với số dư 2.26, −1.13, −1.13; ảnh bìa riêng cho từng nhóm.
- **Điểm mạnh:** hành động đổi theo chiều nợ, trang của người nợ mình có Send reminder, trang của mình có Settle up; dòng “All or part of what you owe” báo trước là trả một phần được; khách vào bằng link web.
- **Điểm yếu:** không có phép tính dẫn tới số dư; Settle up vẫn hiện khi bằng 0.00.

#### CP-E: Vipps Settlement (theo module) — 4,72 sao

- **Nguồn:** [Calculating expenses](https://mobbin.com/flows/91de0fd0-fc41-4b48-9b2c-a0d359f8a81b), [Settlement settings](https://mobbin.com/flows/94986dcb-af94-4462-bd71-69515d87f43c).
- **Bước tái hiện:** mở nhóm, bấm số ở dòng Status, bấm Finish and calculate, xác nhận mọi người đã nhập xong, rồi thấy nút Pay.
- **UI pattern:** khối “You must pay” kèm tổng chi; thẻ “Why don't I have to pay everyone who paid for me?” với nút Explanation.
- **Điểm mạnh:** đặt câu hỏi đúng như người dùng nghĩ, đúng lúc sắp trả; trạng thái đã trả của từng người; nút rời nhóm nói rõ hệ quả.
- **Điểm yếu:** phải kết thúc nhóm mới tính tiền, không hợp với nhóm ở chung lâu dài. Nội dung sau nút Explanation không có trên Mobbin.

#### CP-F: Revolut Group Bills (theo module) — 4,86 sao

- **Nguồn:** [Splitting a bill](https://mobbin.com/flows/dc26942b-ed7e-4fdd-a056-16717405a3d6).
- **Bước tái hiện:** mở nhóm, bấm Add a bill, chọn giao dịch, chọn Amount, Percent hoặc Share, bấm Split with group.
- **UI pattern:** nhóm là một cuộc trò chuyện; mỗi khoản chi và lần trả là một bong bóng.
- **Điểm mạnh:** cách chia ghi bằng chữ, phần từng người hiện cùng màn hình; bong bóng ghi “Marked as paid” nên không nhầm với chuyển tiền.
- **Điểm yếu:** đọc lại số dư phải cuộn qua tin nhắn; nền đen và bong bóng xanh khó quét khi nhiều khoản.

#### CP-G: Buddy (sản phẩm gần) — 4,71 sao

- **Nguồn:** [Settle up between members](https://mobbin.com/flows/9a6f51d4-b8c6-4863-889c-c55c418a19c5), [Shared budget](https://mobbin.com/flows/b6e8c1dc-c110-4597-85e5-8642ca88eb8d).
- **Bước tái hiện:** mở Overview, xem Members, bấm Split rồi Settle up.
- **UI pattern:** ba bước đánh số: How much, Who paid most, Settle up.
- **Điểm mạnh:** cho thấy cả phép tính bằng số thật: $2,000 ÷ 2 = $1,000, một người trả $1,500 nên được nhận $500; ghi rõ khoảng ngày.
- **Điểm yếu:** ảnh chỉ có trường hợp hai người chia đều; không thấy khoản chi nào tạo ra con số.

### 3. D2-03: Báo cáo Insight và Benchmarking

#### 1. Bối cảnh và phạm vi

Mục tiêu là tìm cách các app khác giúp người dùng tin vào con số nợ. Báo cáo dùng 7 đối thủ và 8 tiêu chí ở C.2. Ba mức trong bảng: **Có**, **Một phần**, **Chưa thấy** (không có trong ảnh hoặc tài liệu đã xem, không khẳng định là app không có).

#### 2. Benchmarking

| **Tiêu chí** | **Splitwise 25.10** | **Tricount** | **Settle Up** | **Venmo** | **Monzo** | **Vipps** | **Revolut** | **Buddy** | **Bản redesign** |
|---|---|---|---|---|---|---|---|---|---|
| T1 Giải thích số dư | Một phần, trong Pro | Chưa thấy | Chưa thấy | Một phần, ví dụ chung | Chưa thấy | Chưa thấy | Chưa thấy | Có | Có |
| T2 Vì sao trả người này | Chưa thấy, chỉ có video | Một phần, ở FAQ | Một phần, công tắc | Một phần, ví dụ chung | Chưa thấy | Có nút giải thích | Chưa thấy | Có, 2 người | Có |
| T3 Thấy phần từng người | Chưa thấy trên form | Có | Có | Có | Chưa thấy | Một phần | Có | Chưa thấy | Có |
| T4 Cách chia có tên | Một phần, icon | Có | Có | Một phần, sửa số | Chưa thấy | Chưa thấy | Có | Chưa thấy | Có |
| T5 Ghi nhận khác chuyển tiền | Một phần, báo muộn | Chưa thấy | Chưa thấy | Có | Chuyển trong app | Chuyển trong app | Có | Chưa thấy | Có, báo trước |
| T6 Người chưa có tài khoản | Có, Invited | Có | Có, xem trên web | Một phần, chưa trả được | Có, khách trên web | Chưa thấy | Chưa thấy | Chưa thấy | Giữ như Splitwise |
| T7 Hành động theo chiều nợ | Chưa thấy (UX-10) | Chưa thấy | Một phần, ai nên trả | Một phần | Có | Có | Chưa thấy | Chưa thấy | Có |
| T8 Phong cách | Ảnh bìa, icon màu | Ảnh đời thường, xanh dương | Màu theo nhóm | Trắng, xanh dương | Màu rực, ảnh bìa | Cam và tím | Đen, dạng chat | Trắng, nhiều màu | Xem C.5 |

Kết luận từ bảng: 5 trên 7 đối thủ có ít nhất một phần lời giải cho T1 hoặc T2, nhưng không app nào vừa giải thích bằng số thật của nhóm vừa chỉ ra từng khoản chi tạo ra số đó.

#### 3. Insight

##### IN-01 — Giải thích bằng số của chính người dùng mới có ích

- **Quan sát:** [Buddy](https://mobbin.com/flows/9a6f51d4-b8c6-4863-889c-c55c418a19c5) tính ra $500 qua ba bước với số thật. [Venmo](https://mobbin.com/flows/b3e24e76-7ee6-4e97-bf6c-331e3af489d1) đặt link giải thích dưới số dư nhưng dùng ví dụ John, Alisha, Mary.
- **Ý nghĩa:** Ví dụ chung giúp hiểu quy tắc, nhưng không trả lời “sao tôi nợ $95”.
- **Pain point tuần 1:** UX-01.
- **Cơ hội cho Splitwise Redesign:** đặt phép tính đã trả trừ phần của mình ngay dưới số dư, và số dư sau mỗi khoản chi.
- **Mức ưu tiên:** Cao — số dư là lý do mở app, và là vấn đề số 1 của tuần 1.

##### IN-02 — Câu hỏi về gộp nợ xuất hiện lúc sắp trả tiền

- **Quan sát:** [Vipps](https://mobbin.com/flows/91de0fd0-fc41-4b48-9b2c-a0d359f8a81b) đặt “Why don't I have to pay everyone who paid for me?” ngay dưới nút Pay. [Tricount](https://help.tricount.com/articles/tricount-faqs) phải trả lời cùng câu hỏi ở FAQ. Settle Up chỉ có công tắc.
- **Ý nghĩa:** Người dùng không tìm “simplify debts” trong cài đặt; họ thắc mắc khi thấy tên người nhận.
- **Pain point tuần 1:** UX-02.
- **Cơ hội cho Splitwise Redesign:** chuyển phần này vào Settle up, liệt kê nợ gốc cộng ra đúng số phải trả (IA-01).
- **Mức ưu tiên:** Cao — dễ gây tranh cãi trong nhóm.

##### IN-03 — Người trả, cách chia và từng phần nên nằm trên một màn hình

- **Quan sát:** [Venmo](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888) và [Revolut](https://mobbin.com/flows/dc26942b-ed7e-4fdd-a056-16717405a3d6) đều hiện số tiền từng người ngay trên form. Revolut ghi cách chia bằng chữ. [KOHO](https://mobbin.com/flows/a6ff7fa0-d58f-4200-a783-81d46aeaa3af) báo “The full $0.14 is covered” khi tổng đã khớp.
- **Ý nghĩa:** Người dùng kiểm tra được trước khi lưu, không phải mở lại để đối chiếu.
- **Pain point tuần 1:** UX-03.
- **Cơ hội cho Splitwise Redesign:** giữ form một màn hình, thêm dòng báo khớp tổng và số dư trước, sau khi lưu.
- **Mức ưu tiên:** Cao — đây là việc lặp lại nhiều nhất.

##### IN-04 — “Đã trả” phải nói rõ là ghi nhận hay chuyển tiền

- **Quan sát:** Venmo dùng “Mark as paid” và Revolut ghi “Marked as paid” ngay trên khoản đó. Splitwise chỉ nói “No money has been moved” ở trang chi tiết sau khi lưu.
- **Ý nghĩa:** Một chữ “marked” đủ để tách ghi sổ khỏi chuyển tiền. Người nhận cũng biết cần kiểm tra tài khoản.
- **Pain point tuần 1:** UX-04, UX-08.
- **Cơ hội cho Splitwise Redesign:** báo trước khi xác nhận, và ghi mỗi lần trả thành đúng một dòng, kể cả khi trả cho nhiều nơi.
- **Mức ưu tiên:** Cao — sai lệch về tiền, sửa nhanh.

##### IN-05 — Hành động nên đổi theo chiều của khoản nợ

- **Quan sát:** [Monzo](https://mobbin.com/flows/c71be1b2-24c0-4470-b64e-f13bcfa8e4ca) chỉ hiện Send reminder ở trang của người nợ mình. Splitwise hiện Remind cả khi mình là người nợ.
- **Ý nghĩa:** Nút đúng chiều giúp hiểu ngay ai nợ ai mà không cần nhìn màu.
- **Pain point tuần 1:** UX-10, UX-06.
- **Cơ hội cho Splitwise Redesign:** nợ thì hiện Settle, được nợ thì hiện Remind, bằng 0 thì ẩn cả hai; số tiền luôn có dấu + hoặc −.
- **Mức ưu tiên:** Vừa — ảnh hưởng nhỏ hơn nhưng dễ làm.

##### IN-06 — Hệ quả cần nằm cạnh nút, không nằm ở trang trợ giúp

- **Quan sát:** [Vipps](https://mobbin.com/flows/94986dcb-af94-4462-bd71-69515d87f43c) ghi dưới Leave settlement rằng người khác vẫn thấy mình nợ gì. Monzo ghi “You can't leave before you settle up” dưới nút Leave.
- **Ý nghĩa:** Người dùng biết chuyện gì xảy ra với tiền trước khi bấm.
- **Pain point tuần 1:** UX-09.
- **Cơ hội cho Splitwise Redesign:** ghi hệ quả và số dư còn lại dưới nút Block.
- **Mức ưu tiên:** Vừa — nghiêm trọng nhưng ít gặp.

#### 4. Liên kết với pain points tuần 1

| **Pain point** | **Insight** | **Hướng đi** |
|---|---|---|
| UX-01 Số dư không có phép tính | IN-01 | Phép tính dưới số dư, số dư sau mỗi khoản |
| UX-02 Đơn giản hóa nợ không giải thích | IN-02 | Đưa vào Settle up, cộng từ nợ gốc |
| UX-03 Cách chia nằm khuất | IN-03 | Form một màn hình |
| UX-04 Báo không chuyển tiền quá muộn | IN-04 | Báo trước nút xác nhận |
| UX-08 Khoản tự động không giải thích | IN-04 | Một lần trả là một dòng, mở ra thấy phần trong và ngoài nhóm |
| UX-06, UX-10 Màu và nút sai chiều | IN-05 | Dấu kèm màu, nút theo chiều nợ |
| UX-09 Chặn che mất nợ | IN-06 | Hệ quả ngay dưới nút |
| UX-05, UX-07, UX-11 | Chưa có | Audit đối thủ chưa có bằng chứng liên quan; giữ đề xuất của tuần 1 |

#### 5. Cơ hội khác biệt

| **Mã** | **Cơ hội** | **Vì sao khác** | **Insight** |
|---|---|---|---|
| OP-01 | Mọi số dư mở ra được phép tính bằng khoản chi thật, có số dư sau mỗi dòng | Buddy có phép tính nhưng không có khoản chi; các app khác chưa thấy | IN-01 |
| OP-02 | Giải thích người nhận bằng nợ gốc của chính mình, so sánh cách gộp và không gộp | Vipps, Venmo, Tricount giải thích quy tắc; chưa thấy app nào cho so sánh | IN-02 |
| OP-03 | Thấy số dư trước và sau khi lưu; mỗi lần trả là một dòng duy nhất | Chưa thấy ở 7 đối thủ | IN-03, IN-04 |

#### 6. Đề xuất

- Đi tiếp với OP-01 trước, vì nó quyết định bố cục màn hình chính và hai Look.
- Dùng OP-02 và OP-03 làm khung cho flow F1 và F2.
- Kiểm tra lại các ô “Chưa thấy” trên app thật trước khi dùng bảng này để thuyết phục stakeholder.

### 4. D2-04: User flows

**Dạng sơ đồ:** swimlane. Mỗi làn ngang là một vai: Hệ thống, người đang dùng app, và người còn lại. Dải trên cùng chia flow thành các chặng.

**Ký hiệu:** hình tròn là điểm bắt đầu và kết thúc (nền xanh là kết thúc); chữ nhật xanh là hành động hoặc màn hình; hình thoi là quyết định; ô vàng là cảnh báo hoặc trường hợp bất thường; mũi tên xanh lá là Có, đỏ là Không, nét đứt là quay lại hoặc chờ.

#### F1. Thêm khoản chi

Mã chức năng: EX-01, EX-02, EX-03, EX-04, EX-05, EX-13. Người dùng: Thành viên.

```mermaid
flowchart LR
  subgraph L0["Hệ thống"]
    F1I{"Các phần khớp tổng?"}
    F1X1["Báo “$4.00 left to split” Khóa nút lưu"]
    F1G["Tính phần từng người Người trả nhận xu lẻ"]
    F1J["Hiện số dư trước và sau khi lưu"]
    F1N{"Có mạng?"}
    F1X2["Lưu trên máy, ghi “Waiting to sync”"]
    F1M["Cập nhật số dư của cả nhóm"]
  end
  subgraph L1["Thành viên (bạn)"]
    F1S(("Màn hình nhóm"))
    F1A["Bấm Add expense"]
    F1B["Nhập số tiền và nội dung"]
    F1C["Chọn người trả và người chia"]
    F1D{"Chia đều?"}
    F1H["Nhập số tiền từng người"]
    F1K["Xem lại và bấm Save"]
    F1P["Thấy số dư mới Có nút Undo 6 giây"]
    F1E(("Đã lưu"))
  end
  subgraph L2["Thành viên khác"]
    F1Q["Nhận thông báo có khoản chi mới"]
    F1R{"Đã có tài khoản?"}
    F1T(("Thấy trong Activity"))
    F1U["Hiện là Invited Nhận lời mời tham gia"]
  end
  F1S --> F1A
  F1A --> F1B
  F1B --> F1C
  F1C --> F1D
  F1D -->|Có| F1G
  F1D -->|Không| F1H
  F1H --> F1I
  F1I -->|Có| F1G
  F1I -->|Không| F1X1
  F1X1 -.-> F1H
  F1G --> F1J
  F1J --> F1K
  F1K --> F1N
  F1N -->|Có| F1M
  F1N -->|Không| F1X2
  F1X2 -.->|Có mạng lại| F1M
  F1M --> F1P
  F1P --> F1E
  F1M --> F1Q
  F1Q --> F1R
  F1R -->|Có| F1T
  F1R -->|Không| F1U
```

| **Edge case** | **App xử lý** | **Căn cứ** |
|---|---|---|
| Thiếu số tiền hoặc chưa chọn ai | Khóa nút lưu, ghi rõ còn thiếu gì | Đã có trong prototype |
| Tổng các phần không khớp | Ghi “$4.00 left to split”, không cho lưu | Prototype; [KOHO](https://mobbin.com/flows/a6ff7fa0-d58f-4200-a783-81d46aeaa3af) |
| Chia lẻ xu, ví dụ $10 cho 3 người | Hiện 3.34, 3.33, 3.33 trước khi lưu; người trả nhận phần lẻ | [Venmo](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888) cũng cho người trả nhận phần lẻ |
| Có người chưa có tài khoản | Cho lưu, ghi nhãn Invited cạnh tên | Splitwise, Venmo |
| Mất mạng | Lưu trên máy, đồng bộ khi có mạng lại | Tricount và Settle Up quảng bá dùng được offline. Splitwise xử lý thế nào: Cần kiểm chứng |

#### F2. Thanh toán

Mã chức năng: BL-01 đến BL-06. Người dùng: Thành viên đang nợ. Ví dụ trong nhóm Đà Lạt trip: nợ gốc $106 với Khoa, gộp nợ còn $95.

```mermaid
flowchart LR
  subgraph L0["Hệ thống"]
    F2B["Gộp nợ, tính khoản phải trả"]
    F2C{"Nợ cả ngoài nhóm?"}
    F2X1["Bù trừ: $200 trong nhóm − $20 ngoài nhóm = $180"]
    F2D{"Nợ mấy người?"}
    F2P{"Đã có người ghi khoản này?"}
    F2X2["Hỏi: “Khoa recorded $95 today”"]
    F2Q{"Cùng một lần trả?"}
    F2R["Giữ dòng đã có, không ghi thêm"]
    F2T["Ghi một dòng Payment Cập nhật số dư"]
  end
  subgraph L1["Người nợ (bạn)"]
    F2S(("Màn hình nhóm"))
    F2A["Bấm Settle $95.00"]
    F2G["Chọn một khoản"]
    F2H["Thấy trả ai, bao nhiêu Sửa số để trả một phần"]
    F2I{"Muốn biết vì sao?"}
    F2J["Mở “How we got $95”"]
    F2K["So sánh gộp nợ và nợ gốc"]
    F2M["Đọc “This records a payment. Send the money first.”"]
    F2N["Chuyển tiền bằng app ngân hàng"]
    F2O["Bấm Record payment"]
    F2U["Thấy “You're settled up” Có nút Undo 6 giây"]
    F2E(("Đã ghi"))
  end
  subgraph L2["Người nhận (Khoa)"]
    F2V["Nhận thông báo “You recorded $95”"]
    F2W{"Đã nhận tiền?"}
    F2Y(("Khớp sổ"))
    F2Z["Mở Payment để bình luận hoặc xóa"]
  end
  F2S --> F2A
  F2A --> F2B
  F2B --> F2C
  F2C -->|Không| F2D
  F2C -->|Có| F2X1
  F2X1 --> F2D
  F2D -->|Một| F2H
  F2D -->|Nhiều| F2G
  F2G --> F2H
  F2H --> F2I
  F2I -->|Không| F2M
  F2I -->|Có| F2J
  F2J --> F2K
  F2K --> F2M
  F2M --> F2N
  F2N --> F2O
  F2O --> F2P
  F2P -->|Không| F2T
  F2P -->|Có| F2X2
  F2X2 --> F2Q
  F2Q -->|Có| F2R
  F2Q -->|Không| F2T
  F2T --> F2U
  F2U --> F2E
  F2T --> F2V
  F2V --> F2W
  F2W -->|Có| F2Y
  F2W -->|Không| F2Z
```

| **Edge case** | **App xử lý** | **Căn cứ** |
|---|---|---|
| Nợ cả trong và ngoài nhóm (UX-08) | Ghi một lần trả $180, mở ra thấy $200 của nhóm trừ $20 ngoài nhóm. Không tạo dòng “Settle all balances” | Sửa lỗi tìm thấy ở tuần 1 |
| Trả một phần | Bấm vào số tiền để sửa, ghi rõ còn lại bao nhiêu | [Monzo](https://mobbin.com/flows/c71be1b2-24c0-4470-b64e-f13bcfa8e4ca) ghi “All or part of what you owe” |
| Hai người cùng ghi một lần trả | Hỏi có phải cùng một lần không trước khi ghi thêm | Đề xuất mới. Splitwise xử lý thế nào: Cần kiểm chứng |
| Mình là người được nợ | Nút chính là Remind; vẫn ghi được “I received” | Monzo, sửa UX-10 |
| Có khoản chi mới trong lúc đang xem | Cập nhật số tiền và báo đã đổi, không ghi số cũ | Đề xuất mới |

#### F3. Kiểm tra số dư và sửa khoản sai

Mã chức năng: GR-04, GR-05, GR-06, EX-10, EX-11, EX-12. Người dùng: mọi Thành viên.

```mermaid
flowchart LR
  subgraph L0["Hệ thống"]
    F3B["Tính số dư và số dư sau mỗi khoản"]
    F3J{"Do người khác tạo?"}
    F3X2["Báo trước: “Khoa will be notified”"]
    F3K["Tính số dư trước và sau"]
    F3M["Lưu và ghi lịch sử thay đổi"]
    F3N["Cập nhật số dư của cả nhóm"]
  end
  subgraph L1["Thành viên (bạn)"]
    F3S(("Danh sách nhóm"))
    F3A["Mở nhóm, đọc số dư và phép tính"]
    F3C{"Đúng như nghĩ?"}
    F3E1(("Yên tâm"))
    F3D["Dò cột Balance từng khoản"]
    F3F{"Thấy khoản lạ?"}
    F3X1["Mở Earlier để xem các tháng trước"]
    F3G["Mở tại chỗ: ai trả, chia thế nào"]
    F3H{"Nhập sai?"}
    F3E2(("Đã hiểu số dư"))
    F3I["Bấm Edit và sửa"]
    F3L["Xem lại và bấm Save"]
    F3E3(("Số dư đúng"))
  end
  subgraph L2["Người tạo khoản chi"]
    F3O["Nhận thông báo khoản chi đã đổi"]
    F3P{"Đồng ý?"}
    F3E4(("Xong"))
    F3Q["Bình luận hoặc sửa lại"]
  end
  F3S --> F3B
  F3B --> F3A
  F3A --> F3C
  F3C -->|Có| F3E1
  F3C -->|Không| F3D
  F3D --> F3F
  F3F -->|Không| F3X1
  F3X1 -.-> F3D
  F3F -->|Có| F3G
  F3G --> F3H
  F3H -->|Không| F3E2
  F3H -->|Có| F3I
  F3I --> F3J
  F3J -->|Không| F3K
  F3J -->|Có| F3X2
  F3X2 --> F3K
  F3K --> F3L
  F3L --> F3M
  F3M --> F3N
  F3N --> F3E3
  F3N --> F3O
  F3O --> F3P
  F3P -->|Có| F3E4
  F3P -->|Không| F3Q
```

| **Edge case** | **App xử lý** | **Căn cứ** |
|---|---|---|
| Số dư gồm khoản của tháng trước | Có dòng “Earlier: −$58.00” ở cuối danh sách, bấm để mở | Sửa UX-01, trường hợp $148 và $90 |
| Khoản do người khác tạo | Cho sửa, lưu lịch sử thay đổi và báo người tạo | Splitwise có lịch sử thay đổi. Quyền sửa: Cần kiểm chứng |
| Khoản đã bị xóa | Hiện ở Activity với chữ gạch ngang và Restore | Splitwise (EX-12), giữ nguyên |
| Nhóm đã thanh toán hết | Ghi “You're settled up”, vẫn xem được phép tính | Splitwise |

### 5. D2-05: Moodboard và 2 Look

**Màn hình chính:** màn hình nhóm “Đà Lạt trip” (GR-04, GR-05).

**Business goal và persona**

Dự án là concept nên business goal lấy từ mục tiêu ở tuần 1. Ba persona dưới đây suy ra từ vai trò, chưa phỏng vấn: Cần kiểm chứng.

| **Persona** | **Cần gì** | **Ảnh hưởng tới Look** |
|---|---|---|
| Người hay ứng tiền | Chắc chắn nhóm trả đủ, tìm nhanh khoản nhập sai | Số thẳng cột, dễ dò từng dòng |
| Người chỉ muốn trả cho xong | Biết ngay trả ai, bao nhiêu | Một số lớn, một nút chính |
| Người mới được mời | Hiểu app mà không cần học | Chữ thường ngày, nhìn hình cũng hiểu |

**Từ khóa thị giác:** Look A: rõ ràng, chính xác, yên tĩnh. Look B: dễ hiểu, gần gũi, có nhịp.

**Moodboard**

| **Tham khảo** | **App Store** | **Lấy gì** | **Dùng cho** |
|---|---|---|---|
| [Public, History](https://mobbin.com/screens/18138419-ad19-4828-9007-c65c1d2b7a70) | 4,68 | Danh sách chỉ có đường kẻ, không thẻ | Look A |
| [Upwork, Transaction history](https://mobbin.com/screens/fdc873b2-9541-4c46-a98f-f12610d00d0d) | 4,64 | Số thẳng cột phải, nhóm theo ngày | Look A |
| [Swiggy, lịch sử ví](https://mobbin.com/screens/199f0154-702c-4add-8132-5b72ca59648b) | 4,44 | Đường kẻ kiểu biên lai, dấu + và − rõ | Look A |
| [Buddy, Settle up](https://mobbin.com/flows/9a6f51d4-b8c6-4863-889c-c55c418a19c5) | 4,71 | Phép tính viết thành từng dòng | Look A |
| [Monzo, Split](https://mobbin.com/flows/5c11b2f5-4b3c-4f24-98cc-b94a86f5d84f) | 4,86 | Khối màu lớn ở đầu, người có màu riêng | Look B |
| [Starling, Transactions](https://mobbin.com/screens/5f00713b-a76e-45eb-8ca6-694eb41fd744) | 4,87 | Thẻ theo ngày, tổng của ngày bên phải | Look B |
| [Cleo, Budget](https://mobbin.com/screens/d1d13fc6-5d1c-4250-8b9a-f9b668d06428) | 4,68 | Số đậm, cá tính, vẫn dễ đọc | Look B |
| [Settle Up](https://apps.apple.com/app/id737534985) | 4,82 | Vẽ số dư thành hình | Look B |

#### Look A: Statement

Màn hình đọc như một bảng sao kê. Phép tính viết thành cột dọc, thẳng hàng với cột Balance của danh sách. Danh sách bắt đầu từ “Trip starts $0.00”, nên cộng từ dưới lên sẽ ra đúng −$95.00.

- **Layout:** một cột, đường kẻ mảnh, không thẻ; hai cột số Change và Balance.
- **Màu:** nền trắng, chữ #10231F, chỉ số tiền có màu; nút chính #0B3B33.
- **Typography:** Archivo, số in hẹp để so sánh theo cột.
- **Ưu điểm:** dò lỗi nhanh nhất; tương phản cao; phóng to danh sách dài vẫn gọn; gần với prototype đang có nên ít việc hơn.
- **Nhược điểm:** nhiều số, có thể khô với người mới; ít nhận diện riêng; cần người dùng hiểu cột Balance.

#### Look B: Trip line

Số dư được vẽ thành một đường theo thời gian: mỗi bậc là số dư sau một khoản chi. Người dùng thấy ngay khoản nào kéo mình xuống và khoản nào kéo lên.

- **Layout:** nửa trên là khối xanh đậm với số lớn và biểu đồ; nửa dưới là thẻ theo ngày, có ảnh đại diện người trả.
- **Màu:** khối #0B3B33, nền danh sách #E3EFE9, thẻ trắng; cam nhạt #FFB48A cho số nợ trên nền tối và cho nút Settle.
- **Typography:** Bricolage Grotesque, tiêu đề và số có nét riêng.
- **Ưu điểm:** hiểu bằng mắt trước khi đọc số; có nhận diện riêng; thấy rõ ai trả.
- **Nhược điểm:** biểu đồ chỉ rõ với khoảng 3 đến 12 khoản, danh sách dài phải gộp theo ngày; số trong thẻ khó dò theo cột hơn; font mới nằm ngoài ràng buộc Archivo; thêm việc làm component.

#### So sánh hai Look

| **Tiêu chí** | **Look A: Statement** | **Look B: Trip line** |
|---|---|---|
| Giải thích số dư (UX-01) | Mạnh: cộng dọc theo cột | Mạnh: nhìn đường đi của số dư |
| Tìm khoản sai | Nhanh, hai cột thẳng hàng | Nhanh với khoản lớn, chậm với khoản nhỏ |
| Nhóm có nhiều khoản | Tốt | Cần gộp biểu đồ theo ngày hoặc tuần |
| Người mới | Cần đọc | Dễ vào hơn |
| Nhận diện | Trung tính | Rõ |
| Tương phản thấp nhất của chữ | 5,28:1 | 5,28:1 |
| Theo ràng buộc thương hiệu | Đủ | Đúng màu và ý nghĩa màu, đổi font |
| Công sức làm tiếp | Nhỏ | Vừa |

**Đề xuất:** chọn Look A làm nền, vì mục tiêu số 1 là dò và tin con số, và nó dùng được cho nhóm nhiều khoản chi. Có thể mang biểu đồ của Look B vào Summary. Nhận định về người mới và tốc độ dò lỗi là suy luận, cần thử với người dùng. **Quyết định của stakeholder:** chọn Look B, Trip line, ngày 25/12/2026.

## D. Checklist

### 1. Checklist Look & Feel

Kết quả: **Đạt / Có vấn đề / Chưa đủ dữ liệu / Không áp dụng**.

- [x] Các Look dùng cùng một màn hình chính, cùng nội dung và chức năng. **Đạt.**
- [x] Các Look khác nhau rõ về layout, màu sắc và typography. **Đạt.**
- [x] Tất cả Look đều theo brand guideline (màu sắc, font chữ, logo). **Chưa đủ dữ liệu:** chưa có guideline chính thức. Look A theo đủ ràng buộc của concept; Look B đổi font.
- [x] Đúng kích thước màn hình 393 × 852 pt và ngôn ngữ giao diện tiếng Anh. **Đạt.**
- [x] Chữ dễ đọc, tương phản đủ. **Đạt:** mọi cặp màu chữ từ 5,28:1, trên mức 4,5:1. Chưa thử phóng chữ và VoiceOver.
- [x] Hành động chính nổi bật, phân cấp thông tin rõ. **Đạt**, theo đánh giá của người thiết kế.
- [x] Có moodboard và từ khóa thị giác gắn với business goal và persona. **Đạt**, persona là giả định.
- [x] Có phân tích ưu và nhược điểm cho từng Look. **Đạt.**

### 2. Checklist cuối tuần

- [ ] D2-01: IA và Sitemap đã thống nhất với mentor. **Chưa:** có bản đề xuất, chưa chạy card sorting.
- [x] D2-02: Competitor audit tối thiểu 3 đối thủ, có bằng chứng. **Đạt:** 7 đối thủ.
- [x] D2-03: Báo cáo Insight và Benchmarking, liên kết pain points tuần 1. **Đạt:** 6 insight.
- [x] D2-04: User flow cho 3 tính năng, có happy path và edge case quan trọng. **Đạt**, chờ mentor review.
- [x] D2-05: Moodboard và 2 Look, kèm phân tích ưu và nhược điểm. **Đạt.**
- [x] Hướng thị giác đã được stakeholder xác nhận: Look B, Trip line, ngày 25/12/2026.

## E. Nguồn tham khảo

Điểm lấy từ App Store ngày 25/12/2026, ở quốc gia ghi trong bảng. Chỉ dùng app trên 4,0. Mercury và N26 có mẫu phù hợp trên Mobbin nhưng không lấy được điểm nên không dùng.

| **App** | **Điểm (số lượt, nước)** | **Nguồn đã xem** |
|---|---|---|
| Splitwise (bản gốc) | 4,04 (30.515, Mỹ) | [65 flow trên Mobbin, xem tuần 1](https://mobbin.com/apps/splitwise-ios-307b3e34-5305-4a42-913e-37461bee2cdb/ddf08f93-4948-46ad-91b6-c885f661bb45/flows) |
| Tricount | 4,88 (7.966, Mỹ) | [App Store](https://apps.apple.com/us/app/tricount/id349866256), [FAQ](https://help.tricount.com/articles/tricount-faqs) |
| Settle Up | 4,82 (1.816, Mỹ) | [App Store](https://apps.apple.com/app/id737534985) |
| Venmo | 4,85 (15.476.607, Mỹ) | [Mobbin](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888) |
| Monzo | 4,86 (382.653, Anh) | [Mobbin](https://mobbin.com/flows/c71be1b2-24c0-4470-b64e-f13bcfa8e4ca) |
| Vipps | 4,72 (986.627, Na Uy) | [Mobbin](https://mobbin.com/flows/91de0fd0-fc41-4b48-9b2c-a0d359f8a81b) |
| Revolut | 4,86 (1.122.100, Anh) | [Mobbin](https://mobbin.com/flows/dc26942b-ed7e-4fdd-a056-16717405a3d6) |
| Buddy | 4,71 (9.728, Mỹ) | [Mobbin](https://mobbin.com/flows/9a6f51d4-b8c6-4863-889c-c55c418a19c5) |
| KOHO | 4,79 (94.924, Canada) | [Mobbin](https://mobbin.com/flows/a6ff7fa0-d58f-4200-a783-81d46aeaa3af) |
| Quỹ nhóm MoMo | 4,37 (403.978, Việt Nam) | [Trang Quỹ nhóm](https://www.momo.vn/tai-chinh/quy-nhom) |
| Public | 4,68 (86.358, Mỹ) | [Mobbin](https://mobbin.com/screens/18138419-ad19-4828-9007-c65c1d2b7a70) |
| Upwork | 4,64 (72.631, Mỹ) | [Mobbin](https://mobbin.com/screens/fdc873b2-9541-4c46-a98f-f12610d00d0d) |
| Swiggy | 4,44 (2.131.222, Ấn Độ) | [Mobbin](https://mobbin.com/screens/199f0154-702c-4add-8132-5b72ca59648b) |
| Starling | 4,87 (642.768, Anh) | [Mobbin](https://mobbin.com/screens/5f00713b-a76e-45eb-8ca6-694eb41fd744) |
| Cleo | 4,68 (278.226, Mỹ) | [Mobbin](https://mobbin.com/screens/d1d13fc6-5d1c-4250-8b9a-f9b668d06428) |

**Phương pháp:** [Nielsen Norman Group, Card Sorting: How Many Users to Test](https://www.nngroup.com/articles/card-sorting-how-many-users-to-test/).

**Mẫu tài liệu:** [Research-Activity (FigJam)](https://www.figma.com/board/rd2rPOo3s6zLMoGkhYTBoU/Research-Activity?node-id=0-1&t=vDoubTzFE5aJWyON-1) là mẫu đi kèm brief tuần 2; chưa mở để đối chiếu.
