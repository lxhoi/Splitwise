# Tuần 3: Học giao diện từ app trên 4,4 sao

Ngày làm: 26/12/2026. Yêu cầu của Hoi: học trên Mobbin từ app có điểm trên 4,4 sao, sửa giao diện prototype, rồi báo cáo reference đã học.

**Phạm vi:** sửa cách trình bày của các màn chính trong app SwiftUI. Giữ nguyên Look B, Trip line: màu, font và biểu đồ bậc thang không đổi.

## 1. Đã học gì và đã sửa gì

| # | Reference trên Mobbin | Điều học được | Đã sửa trong prototype |
| --- | --- | --- | --- |
| 1 | Starling, [màn chính](https://mobbin.com/screens/324339fa-f51e-44f3-a68b-54aadf227f18) | Dưới số dư lớn có hai cột tách số đó ra | Thẻ tổng ở Groups và Friends có thêm hai cột “You owe” và “You get back” |
| 2 | Venmo, [Group summary](https://mobbin.com/screens/51f30af4-15ed-4a0e-88ab-8e2ce44482b6) | Cạnh số tiền ghi luôn tiền đó đến từ ai | Thẻ nhóm ghi việc cần làm, ví dụ “Pay Khoa”, thay cho “4 people” |
| 3 | Cash App, [quỹ chung](https://mobbin.com/screens/fb36c473-4aaa-4a99-ae25-f2082602fde9) | Ảnh thành viên xếp chồng cho biết ai tham gia | Thẻ nhóm hiện mặt thành viên xếp chồng |
| 4 | Revolut, [màn chính](https://mobbin.com/screens/e93d0c63-dfcf-4eb2-bd22-0be63f571215) | Bốn nút tròn rộng bằng nhau, thấy hết không cần kéo | Màn nhóm có bốn nút Balances, Summary, Whiteboard, Export; trước đây nút thứ ba bị cắt và nút thứ tư bị khuất |
| 5 | Lloyds, [danh sách giao dịch](https://mobbin.com/screens/00c91d4e-b681-4e5f-8a2f-a652026da1ca) | Dưới mỗi giao dịch có số dư ngay sau giao dịch đó | Mỗi dòng trong nhóm có “Balance −$95.00”, đọc từ dưới lên là hiểu vì sao nợ số này |
| 6 | Lloyds, [chi tiết giao dịch](https://mobbin.com/screens/793b2b0a-560c-4768-b138-e94150930e53) | Có dòng “Balance after transaction” | Chi tiết khoản chi hiện số dư trước và sau |
| 7 | Monzo, [tìm giao dịch](https://mobbin.com/screens/2c2b2c81-2083-425b-aea7-aa3ea8bd861f) | Phần lẻ nhỏ hơn phần nguyên | Các số tiền lớn có phần xu nhỏ hơn |
| 8 | Venmo, [chia tiền](https://mobbin.com/screens/55e96f7a-5bfc-41ff-b525-98ebf656adbb) và Monzo, [chi tiết có chia tiền](https://mobbin.com/screens/dffd4e28-a08a-438c-b73a-c3ff6df582e5) | Thấy từng người và phần của họ ngay cạnh tổng | Màn thêm khoản chi hiện mặt và phần tiền của từng người ngay dưới ô số tiền; chạm để bỏ một người ra khi chia đều |
| 9 | Monzo, [chuyển tiền](https://mobbin.com/screens/cf5a06c8-e04e-4dc0-a3aa-be22e8e8cee3) | Nút đổi chiều nằm ngay cạnh hai bên gửi và nhận | “Switch direction” thành nút tròn cạnh hai người, bớt một dòng chữ |
| 10 | Public, [nạp tiền](https://mobbin.com/screens/150e4735-f681-4e48-9f12-350a3842c551) | Có sẵn vài số tiền để chọn nhanh | Màn trả tiền có nút “Full” và “Half” |
| 11 | Cash App, [đã gửi tiền](https://mobbin.com/screens/e2f3dd05-7f46-45fc-801c-8492a1314a79) và Starling, [đã thanh toán](https://mobbin.com/screens/3c46b304-4259-4c8f-89cd-c2a54b3f1ebf) | Sau khi trả có một màn xác nhận: một câu, chi tiết, nút Done | Màn mới “Payment recorded”: đã trả ai bao nhiêu, còn nợ bao nhiêu, Done và Undo; trước đây chỉ có một dòng thông báo ngắn |
| 12 | Starling, [Spending](https://mobbin.com/screens/d4ff60a4-3aa0-49a3-b301-b0a57aa80d0f) và Copilot, [Categories](https://mobbin.com/screens/cee0bf4c-54a2-4ce8-8bba-4267b38eea12) | Mỗi danh mục có số khoản, phần trăm và thanh so sánh | Biểu đồ danh mục đổi từ vòng tròn sang thanh; vòng tròn cũ khó đọc khi một danh mục chiếm 90% |
| 13 | Public, [History](https://mobbin.com/screens/18138419-ad19-4828-9007-c65c1d2b7a70) | Lịch sử chia theo “Today”, “Last 30 days” | Activity chia theo “Today”, “Last 7 days”, rồi từng tháng |

Ngoài ra, nhãn lọc “Open balances” rút thành “Open” để bốn nút lọc nằm vừa một hàng.

## 2. Điểm App Store của các app đã dùng

| App | Điểm (số lượt) | Quốc gia | Ngày của số liệu |
| --- | --- | --- | --- |
| Starling | 4,87 (642.768) | Anh | 25/12/2026 |
| Monzo | 4,86 (382.653) | Anh | 25/12/2026 |
| Revolut | 4,86 (1.122.100) | Anh | 25/12/2026 |
| Venmo | 4,85 (15.476.607) | Mỹ | 25/12/2026 |
| [Cash App](https://apps.apple.com/us/app/cash-app/id711923939) | 4,8 (8,9 triệu) | Mỹ | Bản lưu của trang App Store ngày 11/12/2026 |
| [Lloyds Mobile Banking](https://apps.apple.com/gb/app/lloyds-mobile-banking/id469964520) | 4,8 (2,8 triệu) | Anh | Bản lưu ngày 03/12/2026 |
| [Copilot](https://apps.apple.com/us/app/copilot-track-budget-money/id1447330651) | 4,8 (31 nghìn) | Mỹ | Bản lưu ngày 21/12/2026 |
| Public | 4,68 (86.358) | Mỹ | 25/12/2026 |

Điểm ngày 25/12/2026 lấy từ bảng nguồn trong tài liệu Tuần 2, `docs/tuan-2-define-look-feel.md`.

## 3. Đã xem nhưng không dùng

- N26, Google Pay và PayPal có màn phù hợp trên Mobbin, nhưng chưa có điểm App Store đã kiểm tra. Không dùng làm reference.
- Nút ẩn số dư của Starling là một tính năng mới, không phải chỉnh giao diện. Chưa thêm.

## 4. Cần kiểm chứng

- Các thay đổi dựa trên việc xem màn hình của app khác, chưa thử với người dùng. Cần kiểm chứng xem người dùng có hiểu “Balance” trên từng dòng không.
- Component mới (nhóm ảnh thành viên, nút tròn, số tiền lớn, màn “Payment recorded”) chưa có ở trang “Tuần 3” trong Figma.
