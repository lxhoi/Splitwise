# Bản xem trước: icon khối 3D, UI thoáng

Ngày: 27/12/2026. Trạng thái: Hoi duyệt bản 3 ngày 28/12/2026, app làm theo bản này. Giữ logo, tên và màu của Splitwise. Mọi hình vẽ mới, không lấy từ app nào dưới đây.

| App | Điểm App Store | Màn đã xem | Học được |
| --- | --- | --- | --- |
| [Grab](https://apps.apple.com/sg/app/grab-food-delivery-taxi-ride/id647268330) | 4,8 (255 nghìn), Singapore, 27/12/2026 | [Trang chủ](https://mobbin.com/screens/f1e407a2-8a9c-463c-ae6e-9d1666629696), [Liên hệ khẩn cấp](https://mobbin.com/screens/e54f07eb-a97b-4280-862f-effc682a49f7) | Icon là đồ vật 3D không viền, đặt trên ô màu nhạt; người vẽ phẳng, có nét mặt |
| [Uber Eats](https://apps.apple.com/us/app/uber-eats-food-groceries/id1058959277) | 4,8 (11 triệu), Mỹ, 06/12/2026 | [Danh mục món](https://mobbin.com/screens/f491a829-d30e-4561-abd7-0339cc7a44ef), [Promotions](https://mobbin.com/screens/fa0d2e6e-258d-4f9a-8236-c59961196b37) | Mỗi vật chỉ vài sắc độ, sáng tối tạo khối; bàn tay phẳng hai tông |
| [Coinbase](https://apps.apple.com/us/app/coinbase-buy-crypto-stocks/id886427730) | 4,7 (1,8 triệu), Mỹ, 24/12/2026 | [Trang chủ](https://mobbin.com/screens/fac68d02-2750-4ee8-9f41-768f9121be14), [Biểu đồ](https://mobbin.com/screens/e65a4643-7da5-47f9-b7f5-2d2ea630c865), [Tab gạch chân](https://mobbin.com/screens/e0620e8b-170f-4f5d-9883-dfe14125eb48), [Nhập số tiền](https://mobbin.com/screens/de0ac07b-d9b0-4ecc-b2ce-cc2c0d126f93) | Nền trắng, số lớn bên trái, hàng không có thẻ bao, biểu đồ chấm, hai nút ghim ở đáy |

- `icon-minh-hoa.png`: 16 icon, vật bị cắt và khép lại, 2 tranh.
- `man-hinh.png`: 6 màn Welcome, Groups, Group, Add expense, Settle up, Payment recorded. Dữ liệu mẫu.
- `nguon/`: mã dựng icon (three.js), tranh và màn hình.

## Bản 2: icon và hình minh hoạ 2.5D

Hoi góp ý “icon + illustration 2.5D hơn” ngày 27/12/2026. Mọi hình cùng một góc isometric, mỗi màu chỉ có ba sắc độ phẳng (mặt trên sáng, mặt trái vừa, mặt phải tối), không bóng loáng, không viền. Tranh có người dựng cùng góc và cùng bảng màu.

- `icon-minh-hoa-2-5d.png`: 16 icon, vật bị cắt và khép lại, 3 tranh.
- `man-hinh-2-5d.png`: 6 màn với bộ hình mới.
- Mã dựng: `nguon/m2.js`. Bản 1 giữ lại để so sánh.

## Bản 3: theo hai ảnh mẫu của Hoi

Hoi gửi hai ảnh làm mẫu “style illustration và icon” ngày 27/12/2026. Ảnh mẫu không lưu trong repo; mọi vật dưới đây dựng mới.

- **Icon:** nhìn chính diện, khối tròn mềm, màu chuyển bằng hạt, một hướng sáng từ trên trái.
- **Tranh:** vật có chất liệu thật (giấy, nhựa, kim loại, kính mờ), nghiêng và xếp chồng lơ lửng trên nền chuyển màu.
- Vẫn dùng chung bảng màu Splitwise và ý cắt 30°.
- `icon-minh-hoa-ban-3.png`: 16 icon, vật bị cắt và khép lại, 3 tranh. `man-hinh-ban-3.png`: 6 màn.
- Mã dựng bằng Blender (gói `bpy` 4.5): `nguon/lib.py`, `nguon/icons.py`, `nguon/scenes.py`.
