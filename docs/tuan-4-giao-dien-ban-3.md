# Tuần 4: Giao diện bản 3

Hoi duyệt cả hình và UI ngày 28/12/2026. App làm theo bản này. Nguồn học, điểm App Store và link từng màn ở [README của bản xem trước](../design/proposals/giao-dien-3/README.md).

## 1. Vì sao đổi lần nữa

Bản “Cắt ra, khép lại” có khối màu lớn, thẻ và viền than dày ở mọi nơi. Hoi yêu cầu học cách vẽ của Grab, Uber Eats và cách làm UI của Coinbase, rồi góp ý qua ba bản:

| Bản | Hoi góp ý | Đổi |
| --- | --- | --- |
| 1. Khối 3D bóng, người vẽ phẳng | “icon + illustration 2.5D hơn” | Góc isometric, ba sắc độ phẳng |
| 2. Isometric | Gửi hai ảnh mẫu “style illustration và icon” | Dựng lại trong Blender theo tinh thần ảnh mẫu |
| 3. Hạt và chất liệu thật | Duyệt | Đưa vào app |

## 2. Giữ lại

- Logo, tên app, màu gốc, hai font, mọi tính năng và phép tính.
- Hình của nhóm cắt theo số người, góc 30°. Còn nợ thì hở, trả hết thì khép lại.

## 3. UI

| Chỗ | Trước | Bây giờ |
| --- | --- | --- |
| Nền | Khối xanh đầu trang, nền xám nhạt, thẻ trắng | Nền trắng, danh sách không có thẻ bao, vạch mảnh giữa hai phần |
| Trang Groups | Mỗi nhóm một thẻ cao gần 200 pt | Mỗi nhóm một hàng 74 pt, nên thấy nhiều nhóm hơn |
| Đầu trang | Tiêu đề lớn | Ô tìm kiếm; số dư, rồi hai hàng “You owe” và “You get back” |
| Gợi ý | Nút nhỏ trên từng thẻ nhóm | Một thẻ xám: khoản trả đầu tiên khép lại phần nợ của bạn trong một nhóm |
| Biểu đồ số dư | Bậc khối trắng và than, có icon | Đường bậc trên nền chấm; dưới vạch đứt là đang nợ, trên vạch là được nhận |
| Tab | Viên thuốc | Gạch chân |
| Thanh dưới cùng | Thanh tối nổi, nút cộng ở giữa | Thanh trắng có nhãn; Settle up và Add expense ghim ngay trên thanh |
| Add expense | Khối xanh, bàn phím hệ thống | Số tiền lớn, bàn phím số có sẵn trong màn, nên vẫn thấy phần chia khi gõ |

## 4. Màu

| Vai trò | Token | Mã | Tương phản đã tính |
| --- | --- | --- | --- |
| Chữ, nút chính | `ink`, `action` | #373B3F | Chữ trắng trên nút 11,29:1 |
| Nút phụ | `tint`, `onTint` | #D9F3EC, #10604F | 6,40:1 |
| Mảng xám, nút nhẹ | `soft` | #EEF2F1 | Chữ phụ #5F6569 5,24:1 |
| Ô sau icon | `tile` | #E6F6F1 | Không mang chữ |
| Link, tab, tiền được nhận | `brand`, `owed` | #147965 | 5,31:1 trên trắng |
| Tiền đang nợ | `owe` | #C24400 | 5,10:1 trên trắng |
| Settle up | `settle` | #EC5600 | Chữ trắng 3,56:1, đủ cho chữ 19 pt đậm |
| Mã tiền tệ cạnh số tiền | không có token | #8A9593 | 3,09:1, đủ cho chữ 68 pt |

## 5. Bộ hình

32 icon và 6 cảnh, dựng bằng Blender. Cách xuất lại ở [`design/illustrations/README.md`](../design/illustrations/README.md).

- App tự cắt hình nguyên thành mảnh, nên không cần xuất riêng từng số người.
- Máy bật giảm chuyển động thì hình đổi trạng thái ngay, không chạy.

## 6. Chuyển động

| Chỗ | Chuyển động | Chạy khi nào |
|---|---|---|
| Pizza ở số dư tổng | Bánh co lại lấy đà, lưỡi dao chém qua trong 0,07 giây ở góc 30°, các miếng văng rộng rồi về chỗ | Mở tab Groups hoặc Friends |
| Khung Start your first group | Năm vật lơ lửng lệch nhịp. Khi vuốt, vật gần (vé, ly) chạy nhanh hơn trang, vật xa (đồng xu, vali) chạy chậm lại; vuốt nhanh thì bay mạnh hơn rồi êm dần. Không vật nào bị khung cắt | Luôn chạy khi khung đang hiện |
| Icon Type | Vali kéo tay cầm rồi nghiêng, mái nhà nhấc lên, hai trái tim đập, cờ lều bay | Chạm vào ô đó |

Reduce Motion: mọi hình đứng yên ở trạng thái cuối. Cần kiểm chứng: chưa xem ba chuyển động này trên Simulator.

## 7. Còn lại

- Người dùng có hiểu “số mảnh là số người” hay không: Cần kiểm chứng.
- Case study trên bryan-le đã theo bản này. File Figma cũng vậy, cập nhật ngày 28/12/2026.
