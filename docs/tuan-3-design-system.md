# Tuần 3 – Dự án Splitwise Redesign (iOS)

> Cập nhật 28/12/2026: design system và 16 màn hình của tuần này theo giao diện bản 3, giống app. Hai bản trước còn trong lịch sử phiên bản của file Figma. Lý do và nguồn nằm trong `docs/tuan-4-giao-dien-ban-3.md`.

## Design: Design System và thiết kế tính năng

## A. Brief tuần 3

### 1. Bối cảnh

Tuần 2 đã có IA và Sitemap đề xuất, 3 user flow dạng swimlane, benchmarking và hướng thị giác. Ngày 25/12/2026, stakeholder chọn Look B, Trip line. Phần chuyển tiếp từ tuần 2: chưa chạy card sorting với người thật, nên IA vẫn là giả thuyết. Tuần 3 chuyển sang thực thi: tổ chức file Figma, xây design system, dùng AI lên wireframe cho 3 flow và thiết kế hoàn chỉnh tính năng đầu tiên.

### 2. Mục tiêu tuần

- Có Definition of Done (DoD) và cách tổ chức file dùng chung cho cả dự án.
- Xây design system trên nền Ant Design System v6 do mentor cung cấp, tùy biến theo Look B. Từ 28/12/2026, phần nhìn theo giao diện bản 3.
- Dùng AI lên wireframe cho 3 flow, tự đánh giá rồi chỉnh lại.
- Hoàn thiện 1 tính năng trọng tâm bằng component của design system; 2 tính năng còn lại làm ở tuần 4.

### 3. Đầu vào từ tuần 2

| **Đầu vào** | **Dùng cho** |
|---|---|
| Look B, Trip line ([Tuần 2, C5](https://www.figma.com/design/DZdDaakNOq3i2spaUUGVNG/SplitWise?node-id=9-2922)) | Tùy biến foundation và component |
| Ràng buộc thương hiệu: chỉ làm mới giao diện, giữ tên, icon và màu gốc của Splitwise (#147965, #1D856B, #EC5600), theo yêu cầu ngày 26 và 27/12/2026. Guideline chính thức: Cần kiểm chứng | Ràng buộc khi thiết lập variables và styles |
| IA và Sitemap ([CS-05](https://www.figma.com/design/DZdDaakNOq3i2spaUUGVNG/SplitWise?node-id=12-1594)) | Tên màn hình, tên tab |
| User flow F1, F2, F3 ([swimlane](https://www.figma.com/design/DZdDaakNOq3i2spaUUGVNG/SplitWise?node-id=12-1595)) | Đầu vào cho wireframe AI và màn hình |
| 6 insight và benchmarking (tuần 2, C3) | Chọn pattern cho từng tính năng |
| Ant Design System v6 | Nền của design system |

### 4. Sản phẩm đầu ra

| **Mã** | **Sản phẩm** | **Mô tả** | **Mục liên quan** |
|---|---|---|---|
| D3-01 | File Figma có tổ chức và DoD | Cấu trúc trang và section, quy ước đặt tên, 7 tiêu chí DoD, nhãn tiến độ | B.1, C.1 |
| D3-02 | Design system | 85 variables, 18 text style của app, 1 grid style, 48 component, 32 icon minh hoạ, 6 cảnh và 33 icon nét | B.2, C.2 |
| D3-03 | Wireframe 3 flow | Bản v1 do AI tạo (15 màn), bản v2 đã đánh giá và chỉnh (24 màn) | B.3, C.3 |
| D3-04 | Tính năng “Kiểm tra số dư và sửa khoản sai” | 16 màn hình: 6 happy path, 10 trạng thái và edge case | B.4, C.4 |

### 5. Phạm vi và ràng buộc

- Nền tảng và kích thước màn hình: iOS, 393 × 852 pt.
- Ngôn ngữ giao diện: tiếng Anh; ngày dạng “Nov 14”, tiền dạng $1,234.50. Bản tiếng Việt: Cần kiểm chứng có làm hay không.
- Chỉ làm chế độ sáng. Chế độ tối để tuần sau, vì file Figma đang dùng gói Starter.
- Khối lượng: wireframe cho 3 flow, thiết kế hoàn thiện 1 tính năng.

## B. Task list

Cột Trạng thái ghi đúng tình hình ngày 25/12/2026.

### 1. DoD, tổ chức file và quản lý pages trên Figma

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| FG-01 | Hướng dẫn DoD và cách tổ chức file | DoD, cấu trúc pages, quy ước đặt tên, trạng thái làm việc | Mentor | Đã áp dụng theo file mẫu của mentor |

### 2. Xây dựng design system cho Splitwise Redesign

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| DS-01 | Cung cấp bộ design system tiêu chuẩn | Ant Design System v6 | Mentor | Đã có |
| DS-02 | Đối chiếu bộ tiêu chuẩn | Liệt kê phần giữ, phần chỉnh, phần thêm | Mentee | Xong |
| DS-03 | Thiết lập Foundation | Variables và styles, grid 393 pt | Mentee | Xong bản sáng |
| DS-04 | Tùy biến component theo Look B | Button, Input, Tabs, Alert và các component nền khác | Mentee | Xong |
| DS-05 | Bổ sung component riêng | Trip line, Balance header, Expense row và các component số dư | Mentee | Xong cho tính năng 1 |
| DS-06 | Review design system | Tính nhất quán, trạng thái, đặt tên | Mentor | Chờ mentor |
| DS-07 | Rà soát và chỉnh sửa | Đã tự rà một lượt khi dựng màn hình | Mentee | Chờ góp ý |

### 3. Áp dụng AI để lên wireframe cho flow phức tạp

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| AI-01 | Hướng dẫn dùng AI | Cách viết prompt, cung cấp ngữ cảnh, giới hạn của AI | Mentor | Dùng mẫu prompt trong template |
| AI-02 | Chọn flow phức tạp | F1, F2, F3 của tuần 2 | Mentee, Mentor | Đã đề xuất, chờ mentor |
| AI-03 | Chuẩn bị đầu vào cho AI | Prompt ở mục C.3 | Mentee | Xong |
| AI-04 | Tạo wireframe bằng AI | Claude, 1 lượt, giữ nguyên bản v1 | Mentee | Xong |
| AI-05 | Đánh giá và chỉnh lại | 13 điểm sai, đã sửa trong v2 | Mentee | Xong |
| AI-06 | Review wireframe | Độ đúng logic và cách xử lý kết quả AI | Mentor | Chờ mentor |

### 4. Hoàn thiện thiết kế các tính năng trọng tâm

| **Mã** | **Công việc** | **Mô tả** | **Thực hiện** | **Trạng thái** |
|---|---|---|---|---|
| UI-01 | Chốt danh sách tính năng | Bảng bên dưới | Mentee, Mentor | Đã đề xuất, chờ mentor |
| UI-02 | Dựng màn hình | 6 màn happy path | Mentee | Xong |
| UI-03 | Thiết kế các trạng thái | Trống, đang tải, lỗi, mất mạng và 6 trường hợp khác | Mentee | Xong |
| UI-04 | Dùng nội dung thực tế | Tiếng Anh, số liệu khớp với phần tính tiền của prototype | Mentee | Xong |
| UI-05 | Bổ sung component thiếu | Split detail, Earlier row, History row, Balance change | Mentee | Xong |
| UI-06 | Review thiết kế | Tính nhất quán, logic, dùng đúng design system | Mentor | Chờ mentor |

**Tính năng thiết kế**

| **Tính năng** | **Mã chức năng** | **Hoàn thiện ở** |
|---|---|---|
| Kiểm tra số dư và sửa khoản sai (F3) | GR-04, GR-05, GR-06, GR-07, EX-10, EX-11, EX-12, EX-13 | Tuần 3 |
| Thêm khoản chi (F1) | EX-01, EX-02, EX-03, EX-04, EX-05 | Tuần 4 |
| Thanh toán (F2) | BL-01 đến BL-07 | Tuần 4 |

Chọn F3 trước vì nó giải quyết pain point số 1 (UX-01) và dùng nhiều component nhất, nên cũng là cách thử design system.

## C. Kết quả tuần 3

### 1. D3-01: Tổ chức file và DoD

Cách làm theo [UX-UI Working Ground](https://www.figma.com/design/fulJc039kSdhsdyWlKGzgQ/UX-UI-Working-Ground?node-id=82487-26872) của mentor.

**Cấu trúc file.** Gói Starter chỉ cho 3 trang. Từ 26/12/2026, cả bốn tuần nằm trên trang đầu tiên, mỗi tuần là một section lớn; mỗi trang của mẫu trở thành một section con.

| **Trang trong file mẫu** | **Vị trí trong file SplitWise** |
|---|---|
| UX Research: UX Audit | Section Tuần 1 |
| UX Research: IA & Sitemap, Look & Feel | Section Tuần 2 |
| DoD | Section Tuần 3, mục 0 |
| Local Components | Section Tuần 3, mục 1 và 2 |
| Deliverables | Section Tuần 3, mục 3 và 4 |
| Change Log | `CHANGELOG.md` trong repo |

**Quy ước đặt tên**

| **Đối tượng** | **Quy ước** | **Ví dụ** |
|---|---|---|
| Section | Số thứ tự và tên | 2. Component |
| Màn hình | Mã chức năng / Màn hình / Trạng thái | GR-04 / Group / Empty |
| Component | Tên tiếng Anh, viết hoa chữ đầu | Expense row |
| Variant | Thuộc tính = Giá trị | Tone=Owe, State=Pressed |
| Variable | nhóm/tên theo vai trò, không theo màu | amount/owe |
| Text style | App/Tên cho sản phẩm; Tài liệu/Tên cho tài liệu | App/Body strong |

**Definition of Done.** Một màn hình được gắn nhãn Done khi đạt đủ 7 tiêu chí:

- Giải quyết pain point đã ghi trong UX audit, có dẫn mã.
- Có happy path và các trường hợp ngoại lệ: trống, đang tải, lỗi, thành công, bị khóa.
- Dùng component, variables và styles của design system; không tách component nếu không ghi lý do.
- Đạt WCAG 2.2 AA về tương phản; vùng chạm từ 44 × 44 pt.
- Layer có tên rõ nghĩa, nằm đúng section, thay đổi được ghi vào `CHANGELOG.md`.
- Section có nhãn tiến độ: To-do, In-Progress, Ready for Review, Updating hoặc Done.
- Mentor đã review và không còn góp ý mở.

Các section của tuần 3 đang ở nhãn Ready for Review, vì chưa có review của mentor.

### 2. D3-02: Design system

**Đối chiếu với Ant Design v6.** Giá trị của Ant lấy từ gói `antd` 6.7.5. Component trong Figma được dựng mới bằng Auto Layout, dùng cách gọi vai trò của Ant; không sao chép component từ file Ant, vì Ant viết cho web.

| **Phần** | **Ant v6** | **Splitwise Redesign** | **Quyết định** |
|---|---|---|---|
| Bước spacing | 4, 8, 12, 16, 20, 24, 32, 48 | Như Ant, thêm 2 | Giữ |
| Vai trò màu | Primary, success, warning, error, info; text, bg, border | Cùng vai trò, đổi tên ngắn hơn | Giữ cấu trúc |
| Màu chính | #1677FF | #373B3F cho nút chính, #D9F3EC cho nút phụ, #147965 cho link và tab, #EC5600 cho Settle up | Lấy từ icon và app Splitwise |
| Màu lỗi | #FF4D4F | #B3261E | Chỉnh để đạt AA và khác màu nợ |
| Font | System font, 14 px | Bricolage Grotesque ExtraBold cho tiêu đề, số tiền và nút; Hanken Grotesk 16 pt cho phần để đọc | Chỉnh theo hướng mới và iOS |
| Chiều cao nút | 32, lớn 40 | 54, vùng chạm nhỏ nhất 44 | Chỉnh cho ngón tay |
| Bo góc | 6, lớn 8 | 12, 16, 22, 24, 28, 32; nút, nhãn và chip bo tròn hết | Chỉnh theo hướng mới |
| Button, Input, Tabs, Checkbox, Avatar, Alert, Message, Skeleton, Tag | Có | Có, đủ trạng thái cho cảm ứng (không có hover) | Tùy biến |
| Màu số tiền | Không có | amount/owe, amount/owed trong danh sách; số dư lớn ở đầu trang dùng màu than, kèm chữ “You owe”, “You get back” | Thêm |
| Cut art, Art tile, Trip line, Balance header, Expense row, Split detail, Person row, Earlier row, History row, Balance change, Dock | Không có | Có | Thêm |

**Foundation**

- **Màu:** 22 màu gốc và 42 màu theo vai trò. Component của app chỉ dùng màu theo vai trò.
- **Hình minh hoạ:** 32 icon khối tròn mềm, chuyển màu bằng hạt, và 6 cảnh cho khoảnh khắc lớn. Dựng bằng Blender, chung một bảng màu. Hình của nhóm bị cắt thành số mảnh bằng số người; còn nợ thì hở, trả hết thì khép lại.
- **Icon nét:** 33 icon, cùng một độ dày, chỉ dùng cho nút và thanh điều hướng.
- **Màu tiền trùng họ màu với thương hiệu:** được nhận dùng xanh lá, đang nợ dùng cam, như app gốc. Vì vậy số tiền luôn có dấu + hoặc −, hoặc có chữ “you owe”, “you get back” đi kèm.
- **Kích thước:** 9 bước spacing, 9 mức bo góc, 3 chiều cao control.
- **Chữ:** 18 style, từ Display XL 68 pt tới Micro 12 pt.
- **Grid:** 4 cột, lề 20, khoảng cách 16. Không dùng đổ bóng.

**Tương phản đã tính theo WCAG 2.2**

| **Cặp màu** | **Tỷ lệ** | **Đạt AA** |
|---|---|---|
| Chữ chính trên nền trắng | 11,29:1 | Đạt |
| Chữ phụ trên nền trắng | 5,91:1 | Đạt |
| Chữ phụ trên mảng xám | 5,24:1 | Đạt |
| Chữ chính trên mảng xám | 10,00:1 | Đạt |
| Link và tab trên nền trắng | 5,31:1 | Đạt |
| Mã tiền tệ 68 pt trên nền trắng | 3,09:1 | Đạt (cần 3:1) |
| Số đang nợ trên nền trắng | 5,10:1 | Đạt |
| Số được nhận trên nền trắng | 5,31:1 | Đạt |
| Số đang nợ trên dòng đang nhấn | 4,57:1 | Đạt |
| Chữ trắng trên nút than | 11,29:1 | Đạt |
| Chữ 19 pt đậm trên nút cam | 3,56:1 | Đạt (cần 3:1) |
| Chữ trên nút phụ xanh nhạt | 6,40:1 | Đạt |
| Chữ trắng trên nền tím của gói Pro | 6,16:1 | Đạt |
| Chữ trên nút bị khóa | 5,24:1 | Đạt |
| Chữ lỗi trên nền lỗi | 5,74:1 | Đạt |
| Chữ cảnh báo trên nền cảnh báo | 6,78:1 | Đạt |
| Chữ thành công trên nền thành công | 4,76:1 | Đạt |
| Viền ô nhập trên nền trắng | 3,23:1 | Đạt (cần 3:1) |

**Component**

| **Nhóm** | **Component** | **Trạng thái hoặc variant** |
|---|---|---|
| Khung | Status bar, Nav bar, Search pill, Tab bar, Dock | 4 kiểu thanh trên; 7 nội dung của Dock |
| Hình minh hoạ | Cut art, Art tile | Mở, khép; 32 icon |
| Hành động | Button, Pill, Icon button, Chip, Tabs, Quick actions | Default, Pressed, Disabled, Loading, Selected |
| Nhập liệu | Input, Check row | Default, Focused, Filled, Error, Disabled; On, Off |
| Số dư | Balance header, Trip line, Direction row, Balance change | Owe, Owed, Settled, Empty, Loading |
| Danh sách | Day header, Expense row, Split detail, Person row, Earlier row, History row, Group row | Owe, Owed, Zero; Default, Pressed |
| Thêm khoản chi (tuần 4) | Amount entry, Balance line, Share chip, Item row, Split tabs, Person amount, Number pad, Nav row, Tag | Empty, Filled, Error; On, Off |
| Thanh toán (tuần 4) | Amount line, Pay head, Receipt, Entry head, Promo, Toggle row, Dialog | Owe, Owed, Total; On, Off |
| Phản hồi | Alert, Toast, Empty state, Skeleton row | Info, Success, Warning, Error; có hoặc không có Undo |
| Khác | Avatar, Progress Tag, icon | 4 người và bản chưa có ảnh, 2 cỡ; 5 nhãn tiến độ |

**Cách dùng**

- Mỗi màn hình chỉ có một hành động chính. Nút cam dành cho Settle up, Pay và ghi nhận thanh toán.
- Số tiền luôn có dấu + hoặc − đi cùng màu, để người khó phân biệt màu vẫn đọc được.
- Trip line rõ nhất với 3 đến 12 bậc. Nhóm có nhiều khoản hơn thì gộp theo ngày hoặc tuần.
- Lỗi luôn có biểu tượng và câu nói cách sửa.
- Danh sách nằm thẳng trên nền trắng. Mảng xám nhạt chỉ dành cho ô tìm kiếm, chip và lời nhắc.

### 3. D3-03: Wireframe bằng AI

- Bản AI tạo, giữ nguyên: [wireframe-v1.html](tuan-3/wireframe-v1.html)
- Bản đã chỉnh: [wireframe-v2.html](tuan-3/wireframe-v2.html)

**Prompt đã dùng**

- **Vai trò:** Bạn là UX designer thiết kế wireframe cho app iOS chia tiền nhóm.
- **Bối cảnh:** Splitwise Redesign phục vụ nhóm bạn đi chơi hoặc ở chung cần ghi khoản chi, biết ai nợ ai và ghi lại lần trả tiền. Người dùng: Thành viên, Người được mời.
- **Flow:** F1 Thêm khoản chi, F2 Thanh toán, F3 Kiểm tra số dư và sửa khoản sai, gồm các bước và edge case trong tài liệu tuần 2, mục C.4.
- **Màn hình cần có:** màn hình nhóm, form khoản chi, Settle up, chi tiết khoản chi và các màn kết quả.
- **Ràng buộc:** iOS 393 × 852 pt, giao diện tiếng Anh, ngày “Nov 14”, mọi thành viên có quyền như nhau, chỉ dùng chức năng EX-01 đến EX-14, BL-01 đến BL-07, GR-04 đến GR-07.
- **Trạng thái:** empty, error, loading cho các màn hình liên quan.
- **Đầu ra:** wireframe HTML độ trung thực thấp, ghi chú logic, liệt kê component dự kiến dùng.

**Điều AI làm chưa đúng và cách sửa**

| **Lỗi trong v1** | **Tiêu chí** | **Sửa trong v2** |
|---|---|---|
| Tab tên “Balances” và “Totals” | Nhãn khớp IA | Đổi thành Expenses và Everyone |
| Có nút Scan receipt trong form | Không ngoài phạm vi | Bỏ, vì là chức năng Pro và không thuộc F1 |
| Có cách chia Percent | Không ngoài phạm vi | Bỏ, vì EX-06 chưa vào phạm vi |
| Có dòng Payment method: Cash | Không ngoài function list | Bỏ |
| Nút “Pay $95.00” và câu “Payment sent” | Wording | “I’ve paid Khoa $95.00” và “Payment recorded”, vì app không chuyển tiền |
| Phép tính ghi Linh $5.00, cộng ra $103 | Đúng logic | Linh −$3.00: 106 − 8 − 3 = 95 |
| Báo “Amounts do not match the total” | Wording | “$4.00 left to split” |
| Tách form, cách chia và xem lại thành 3 màn | Bám insight IN-03 | Gộp vào một màn hình |
| Công tắc Simplify debts ở màn riêng | Khớp IA-01 | So sánh hai cách ngay trong Settle up |
| Thiếu chia lẻ xu, người được mời, mất mạng | Edge case F1 | Thêm F1-3, F1-4, F1-7 |
| Thiếu trả một phần, nợ ngoài nhóm, người nhận xem | Edge case F2 | Thêm F2-3, F2-4, F2-7 |
| Sửa khoản của người khác mà không báo trước | Đủ bước của F3 | Thêm câu báo và màn Khoa xem thay đổi |
| Không có trạng thái trống, đang tải, lỗi | Trạng thái | Thêm F3-8, F3-9, F3-10 |

### 4. D3-04: Kiểm tra số dư và sửa khoản sai

**Happy path**

| **Màn hình** | **Mã** | **Giải quyết** |
|---|---|---|
| 1. Đọc số dư | GR-04, GR-05 | UX-01: số dư đi kèm phép tính, Trip line và số dư sau mỗi khoản |
| 2. Mở cách chia tại chỗ | GR-06 | Tìm khoản sai mà không rời màn hình |
| 3. Sửa khoản sai | EX-11 | Báo trước ai sẽ biết, thấy −$95 thành −$85 trước khi lưu |
| 4. Đã sửa | EX-13 | Nhãn Edited và Undo trong 6 giây |
| 5. Khoa xem thay đổi | EX-10, EX-14 | Người tạo thấy số cũ, số mới và ai đã sửa |
| 6. Số dư của mọi người | GR-07 | Cộng lại bằng 0 |

**Trạng thái và edge case**

| **Màn hình** | **Cách xử lý** |
|---|---|
| Trống | Nói màn hình sẽ có gì, một nút Add expense |
| Đang tải | Skeleton giữ nguyên bố cục, không hiện $0.00 giả |
| Lỗi tải | Nói lỗi, có nút Try again |
| Mất mạng | Xem được dữ liệu đã lưu, ghi rõ của lúc nào |
| Được nợ | Bậc nằm trên mốc 0, nút cam vẫn là Settle up để ghi khoản đã nhận |
| Đã thanh toán hết | Vali khép lại, khoản cũ cất gọn và mở lại được |
| Có khoản của tháng trước | Dòng Earlier giữ cho danh sách cộng ra đúng số ở đầu trang |
| Thiếu số tiền | Lỗi ngay dưới ô nhập, khóa nút lưu |
| Các phần chưa khớp | “$10.00 left to split”, khóa nút lưu |
| Khoản đã xóa | Vẫn mở được, xem số dư trước và sau khi khôi phục |

**Phân quyền:** mọi thành viên trong nhóm đều sửa được khoản chi, giống giả định ở F3. Quyền sửa trong Splitwise thật: Cần kiểm chứng.

## D. Checklist

### 1. Wireframe do AI tạo (bản v2)

- [x] Đủ các bước của user flow, không thiếu hoặc thừa bước.
- [x] Có xử lý edge case đã nêu trong flow. Hai trường hợp chưa vẽ: có khoản chi mới trong lúc đang xem Settle up, và mình là người được nợ khi thanh toán. Đã vẽ cùng F2 ở tuần 4.
- [x] Đúng vai trò và phân quyền.
- [x] Nhãn và tên menu khớp với IA và Sitemap.
- [x] Không có chức năng ngoài function list.
- [x] Phân cấp thông tin và hành động chính rõ ràng.
- [x] Đã kiểm tra và sửa lỗi wording.

### 2. Design system

- [x] Dựa trên Ant Design v6, đã tùy biến theo hướng thị giác của dự án.
- [x] Foundation dùng variables và styles.
- [x] Có màu semantic, contrast đạt AA ở các cặp đã tính.
- [x] Thang spacing và typography nhất quán.
- [x] Component tương tác có đủ trạng thái cần thiết.
- [x] Dùng Variants và component properties.
- [ ] Mentor review (DS-06). **Chưa.**

### 3. Tính năng trọng tâm

- [x] Màn hình dùng component và styles từ design system.
- [x] Bám user flow và Sitemap, nhãn khớp IA.
- [x] Phân cấp thông tin rõ, hành động chính nổi bật.
- [x] Có trạng thái empty, error, loading.
- [x] Nội dung tiếng Anh, số liệu cộng khớp, ngày dạng “Nov 3”.
- [x] Khung rộng 393 pt, dùng Auto Layout. Màn nhóm kéo hết chiều dài nội dung để xem được cả danh sách.
- [x] Chữ dễ đọc, contrast đủ.
- [x] Component phát sinh đã được thêm vào design system.
- [ ] Đáp ứng DoD của dự án. **Chưa:** còn thiếu review của mentor.
- [ ] Thử với người dùng. **Chưa:** chưa có ai ngoài dự án dùng thử.

### 4. Cuối tuần

- [x] D3-01: File Figma có cấu trúc, quy ước đặt tên và DoD.
- [x] D3-02: Design system có Foundation và component đủ trạng thái.
- [x] D3-03: Wireframe HTML cho 3 flow, đã đánh giá và chỉnh.
- [x] D3-04: 1 tính năng dùng design system, đủ happy case và edge case.

## E. Nguồn

- Bộ tiêu chuẩn: [Ant Design System v6 (Community)](https://www.figma.com/design/eAPzeT6pwxpRuLge4nbP8p/Ant-Design-System---v6--Community-?node-id=131-1687) và gói [antd trên npm](https://www.npmjs.com/package/antd), bản 6.7.5.
- DoD và cách tổ chức file: [UX-UI Working Ground](https://www.figma.com/design/fulJc039kSdhsdyWlKGzgQ/UX-UI-Working-Ground?node-id=82487-26872).
- Giới hạn của gói Starter: [Create and manage pages, Figma Help Center](https://help.figma.com/hc/en-us/articles/360038511293-Create-and-manage-pages).
- Tương phản: [WCAG 2.2, 1.4.3 Contrast (Minimum)](https://www.w3.org/TR/WCAG22/#contrast-minimum).
- Icon: [Lucide](https://lucide.dev), giấy phép ISC. Hình minh hoạ: dựng riêng cho dự án bằng Blender, mã nguồn ở `design/illustrations`. Font: [Bricolage Grotesque](https://github.com/google/fonts/tree/main/ofl/bricolagegrotesque) và [Hanken Grotesk](https://github.com/google/fonts/tree/main/ofl/hankengrotesk), giấy phép OFL. Ảnh chân dung: Unsplash, nguồn từng ảnh trong `ios/SplitConcept/Photos/CREDITS.md`.
- Tham khảo pattern: [Buddy](https://mobbin.com/flows/9a6f51d4-b8c6-4863-889c-c55c418a19c5) (App Store 4,71) cho phép tính số dư, [Monzo](https://mobbin.com/flows/5c11b2f5-4b3c-4f24-98cc-b94a86f5d84f) (4,86) và [Starling](https://mobbin.com/screens/5f00713b-a76e-45eb-8ca6-694eb41fd744) (4,87) cho hai bản đầu, [Venmo](https://mobbin.com/flows/0e623600-cf40-4591-b6a4-608a08e6c888) (4,85) cho form một màn hình, [Vipps](https://mobbin.com/flows/91de0fd0-fc41-4b48-9b2c-a0d359f8a81b) (4,72) cho lời giải thích lúc trả. Điểm App Store tra ngày 25/12/2026 trong tuần 2.
