# Tuần 3: Font và màu mới

Ngày làm: 26/12/2026. Hoi yêu cầu đổi font chữ và màu sắc, học từ các app trên Mobbin. Hướng này thay font và màu của Look B; bố cục và biểu đồ bậc thang Trip line giữ nguyên.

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

## 3. Bảng màu

| Vai trò | Cũ | Mới |
| --- | --- | --- |
| Khối số dư, link, công tắc (`brand`) | #0B3B33 và #0B7A63 | #2146D0 |
| Chữ, nút chính, mục đang chọn (`ink`) | #10201C | #121A33 |
| Nền (`ground`) | #E3EFE9 | #F2F4F9 |
| Chữ phụ (`muted`) | #4C615A | #565F78 |
| Đường kẻ (`line`) | #CFDDD6 | #DCE1EC |
| Đang nhấn (`pressed`) | #EFF5F2 | #EEF2FC |
| Nút Settle up và nút chính trên màn nền xanh (`settle`) | #FFB48A | #FFD15C |
| Ô icon và chữ viết tắt (`tile`), icon trên đó dùng `brand` | Mỗi nhóm, danh mục một màu | #E6ECFC |
| Được nhận (`owed`) | #0B7A63 | #0A6B41 |
| Đang nợ (`owe`) | #BF3F0C | #C2341D |
| Được nhận trên nền xanh (`mint`) | #9FE3CB | #A6F0C6 |
| Đang nợ trên nền xanh (`peach`) | #FFB48A | #FFDDD2 |

Tương phản đã tính theo WCAG 2.2: thấp nhất trong các cặp đã tính là 4,52:1 (số được nhận trên ô sáng trong khối xanh), mức cần đạt là 4,5:1.

## 4. Còn lại

- File Figma vẫn dùng font và màu cũ. `docs/tuan-3-design-system.md` có ghi chú trỏ sang tài liệu này.
- Cần kiểm chứng với người dùng.
