# Tuần 3: Thẻ nhóm và icon

Ngày làm: 26/12/2026. Hoi yêu cầu thiết kế lại các thẻ nhóm, đặc biệt là icon và màu icon, và không để mỗi icon một màu.

**Cập nhật cùng ngày:** màu icon đổi theo màu Splitwise gốc, icon #147965 trên ô #CCF0E8. Các mã xanh dương bên dưới là của lần đầu.

## 1. Học từ app nào

Chỉ dùng app có điểm App Store trên 4,4.

| Reference trên Mobbin | Điều học được | Áp dụng |
| --- | --- | --- |
| Wealthfront, [chọn danh mục tiết kiệm](https://mobbin.com/screens/cb4116e3-26a0-4a9d-a8e8-4b7937653081) và [danh sách tài khoản](https://mobbin.com/screens/de489ec3-64a3-479f-8d3b-493932cd2517) | Mọi icon cùng một màu tím trên ô tím nhạt; phân biệt bằng hình, không bằng màu | Mọi icon màu xanh dương trên ô xanh nhạt |
| N26, [chọn danh mục](https://mobbin.com/screens/1c66f1a0-991d-4a17-8a93-4280b6eba1e1) | Danh sách danh mục dài vẫn dễ tìm khi icon chỉ có một màu | 14 danh mục khoản chi dùng chung một màu |
| Cash App, [Savings](https://mobbin.com/screens/d9b0b356-d1e6-464d-9541-94eaf32f5c17) | Ô icon cùng một kiểu, tên đậm, dòng phụ nhỏ, trạng thái nằm bên phải | Đầu thẻ nhóm: icon, tên, số người, số dư |
| Starling, [My accounts](https://mobbin.com/screens/00b42533-e9bf-4da3-965a-7bf6c069820c) | Số tiền nằm ngang hàng với tên, chú thích nằm dưới | Số dư ngang hàng với tên nhóm, “you owe” xuống dưới |
| Neo Financial, [Explore products](https://mobbin.com/screens/d4835d81-b763-4321-8769-eb4337b4816d) | Thẻ trắng có nhãn dạng viên thuốc nằm ở hàng riêng dưới phần chính | Hàng dưới của thẻ có mặt thành viên và nút việc cần làm |

Neo Financial cũng có [màn Insights](https://mobbin.com/screens/c15a8a82-db46-4b6b-85f9-a355ca20b9ab) với mỗi danh mục một màu. Dự án không theo cách này, vì Hoi yêu cầu icon một màu.

## 2. Điểm App Store

| App | Điểm (số lượt) | Quốc gia | Ngày của số liệu |
| --- | --- | --- | --- |
| [Wealthfront](https://apps.apple.com/us/app/wealthfront-save-and-invest/id816020992) | 4,8 (18 nghìn) | Mỹ | Bản lưu ngày 23/11/2026 |
| [Neo Financial](https://apps.apple.com/ca/app/neo-financial/id1495268044) | 4,8 (56 nghìn) | Canada | Bản lưu ngày 28/11/2026 |
| [N26](https://apps.apple.com/de/app/n26-love-your-bank/id956857223) | 4,8 (197 nghìn) | Đức | Tra ngày 26/12/2026 |
| Cash App, Starling | 4,8 và 4,87 | Mỹ, Anh | Xem `docs/tuan-3-hoc-giao-dien.md`, mục 2 |

## 3. Đã sửa

- **Màu:** một token mới `tile` #E6ECFC cho ô icon, icon luôn là `brand` #2146D0. Tương phản 6,2:1. Xanh lá và đỏ chỉ còn dùng cho tiền và trạng thái.
- **Icon:** đổi từ nét mảnh sang hình đặc. Chuyến đi dùng vali thay cho máy bay, vì máy bay là danh mục Flight. Khách sạn và tiền nhà dùng giường, để không trùng với nhóm Home.
- **Thẻ nhóm:** hàng trên có icon, tên, số người và số dư. Hàng dưới có mặt thành viên lớn hơn (28 pt, trước là 22 pt) và một nút: “Pay Khoa”, “2 payments” hoặc “Add expense”. Nút mở thẳng màn cần dùng; chạm chỗ khác trên thẻ vẫn mở nhóm.
- **Outside groups:** mỗi người có ảnh, tên và số tiền.
- **Nơi khác:** dòng khoản chi, thanh toán, chọn danh mục, chọn nhóm, thông tin nhóm, biểu đồ và chữ viết tắt của người chưa có ảnh dùng cùng kiểu.

## 4. Cần kiểm chứng

- Người dùng có tìm danh mục nhanh như trước khi không còn màu riêng không.
- Người dùng có hiểu nút trên thẻ mở màn thanh toán, không mở nhóm không.
- File Figma đã có Group card, Icon tile và 18 icon đặc (26/12/2026).
