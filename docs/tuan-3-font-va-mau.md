# Tuần 3: Font và màu mới

Ngày làm: 26/12/2026. Hoi yêu cầu đổi font chữ và màu sắc, học từ các app trên Mobbin. Hướng này thay font và màu của Look B; bố cục và biểu đồ bậc thang Trip line giữ nguyên. Cùng ngày, Hoi đổi màu lần nữa về màu của Splitwise gốc: bảng đang dùng ở mục 3.

## 1. Học từ app nào

Chỉ dùng app có điểm App Store trên 4,4. Nguồn điểm nằm trong `docs/tuan-3-hoc-giao-dien.md`, mục 2.

| Reference trên Mobbin | Điểm | Điều học được | Áp dụng |
| --- | --- | --- | --- |
| Revolut, [màn chính](https://mobbin.com/screens/e93d0c63-dfcf-4eb2-bd22-0be63f571215) | 4,86 | Khối xanh dương đậm ở đầu trang, số dư trắng rất lớn | Khối số dư đổi sang xanh dương |
| Copilot, [Investments](https://mobbin.com/screens/ff5cb687-e8be-493b-b87d-07dd6016d7fe) | 4,8 | Chữ xanh navy trên thẻ trắng, đầu trang xanh dương; font hình học, nét tròn | Chữ màu navy; chọn font hình học, nét tròn |
| Public, [nạp tiền](https://mobbin.com/screens/150e4735-f681-4e48-9f12-350a3842c551) | 4,68 | Nút chính gần đen, chỗ chạm được màu xanh dương | Nút chính và mục đang chọn màu navy; link và công tắc màu xanh dương |
| Starling, [Spending](https://mobbin.com/screens/d4ff60a4-3aa0-49a3-b301-b0a57aa80d0f) | 4,87 | Nền xám rất nhạt, thẻ trắng; xanh lá chỉ dùng cho tiền nhận | Nền xám xanh nhạt; xanh lá chỉ dành cho tiền được nhận và trạng thái đã xong |

Màu vàng của nút Settle up và nút chính trên màn nền xanh là lựa chọn riêng của dự án, không lấy từ app nào ở trên. Lý do: các hành động này cần khác với nút navy, và không được trùng với màu của tiền.

## 2. Font: Plus Jakarta Sans

- Có đủ dấu tiếng Việt và ký hiệu tiền trong app, gồm ₫, ₩ và ฿.
- Có số rộng bằng nhau, nên các cột tiền thẳng hàng.
- Giấy phép SIL OFL, được đi kèm app. Bản gốc ở [Google Fonts](https://github.com/google/fonts/tree/main/ofl/plusjakartasans).
- Đã loại: Be Vietnam Pro và Lexend không có số rộng bằng nhau; Figtree và Outfit thiếu dấu tiếng Việt.
- Đây không phải font của các app ở mục 1. Tên font của các app đó: Cần kiểm chứng.

Dùng 4 độ đậm: Regular, Medium, SemiBold, Bold. Cỡ chữ giữ như design system Tuần 3.

## 3. Bảng màu: theo app Splitwise gốc

Hoi yêu cầu ngày 26/12/2026: đổi toàn bộ sang đúng màu thương hiệu của app cũ. Bảng này thay cho bảng xanh dương, navy và vàng ở lần đổi trước; mục 1 giữ lại làm lịch sử. Font, bố cục và ảnh không đổi.

Mã màu đo từ ảnh các màn Splitwise trên Mobbin, chọn màu chiếm nhiều điểm ảnh nhất trong từng mảng. Ảnh được nén nên có thể lệch vài đơn vị so với mã gốc, và chưa đối chiếu với tài liệu thương hiệu của Splitwise: Cần kiểm chứng.

| Vai trò | Token | Mã | Lấy từ đâu |
| --- | --- | --- | --- |
| Khối số dư, link, icon | `brand` | #147965 | Xanh lá đậm trong hình núi ở [màn chào](https://mobbin.com/screens/6817a5f7-e222-4568-afc4-1487fb2d1670) |
| Nút chính, công tắc, mục đang chọn, cột biểu đồ | `action` | #1D856B | Nút [Log in](https://mobbin.com/screens/fd68fdd3-d40d-4746-84f3-82a2db76626b) |
| Nút Settle up, nút chính trên màn nền xanh và màn Pro | `settle` | #EC5600 | Nút [Settle up](https://mobbin.com/screens/e0d16eba-18ae-4a6f-bd5a-0c7ac71d06c3) và [Get Splitwise Pro](https://mobbin.com/screens/182493bf-cd63-4ba5-bce3-237c6a93f170) |
| Chữ, thông báo ngắn | `ink` | #373B3E | Nút Log in màu than ở [màn chào](https://mobbin.com/screens/6817a5f7-e222-4568-afc4-1487fb2d1670) |
| Nền | `ground` | #F3F5F9 | Ô tìm kiếm ở [Add group members](https://mobbin.com/screens/e4787d0f-ddaa-454c-bb29-c8caf30118b8) |
| Ô icon, chữ viết tắt | `tile` | #CCF0E8 | Ô đang chọn ở [Create a group](https://mobbin.com/screens/e6905c4e-8746-4d89-a542-e3b2464036c6) |
| Đang nhấn, nút nhỏ trên thẻ | `pressed` | #EBF7F3 | Nút View all activity ở [Activity](https://mobbin.com/screens/fc2ae3b0-231d-4171-9d59-55375d138a5b) |
| Gói Pro, chỉ dùng cho Pro | `pro` | #7B46B8 | Công tắc ở [Create a group](https://mobbin.com/screens/e6905c4e-8746-4d89-a542-e3b2464036c6) |
| Được nhận, số lớn trên nền xanh | `mint` | #ABE4D6 | Logo ở màn chào |
| Được nhận | `owed` | #147965 | Cùng màu `brand` |
| Đang nợ | `owe` | #C24400 | Cam của Splitwise, làm đậm để đọc được ở cỡ chữ nhỏ |
| Đang nợ, số lớn trên nền xanh | `peach` | #FFC2A3 | Chọn thêm, cùng tông cam |
| Số nhỏ trên nền xanh | `paleMint`, `palePeach` | #DDF6EF, #FFE8DE | Chọn thêm, để đủ tương phản |
| Chữ phụ, đường kẻ | `muted`, `line` | #5F6569, #DDE1E5 | Chọn thêm, cùng tông than |
| Lỗi và xoá | `danger` | #B3261E | Giữ như cũ |

**Tương phản (WCAG 2.2, đã tính):** chữ trắng trên `action` 4,55:1, trên `brand` 5,31:1; `owe` trên nền 4,67:1; icon trên ô 4,35:1 (cần 3:1). Chữ trắng trên cam #EC5600 chỉ đạt 3,56:1, nên chữ trên nút Settle up tăng lên 19 pt Bold để thuộc nhóm chữ lớn, cần 3:1. Nhờ vậy giữ được đúng màu cam của Splitwise.

**Khác app gốc:** Splitwise dùng nhiều màu cho icon danh mục; dự án vẫn giữ một màu theo quy định của Hoi.

## 4. Còn lại

- File Figma vẫn dùng font và màu cũ. `docs/tuan-3-design-system.md` có ghi chú trỏ sang tài liệu này.
- Cần kiểm chứng với người dùng.
