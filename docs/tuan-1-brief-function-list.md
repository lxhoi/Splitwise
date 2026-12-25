# Tuần 1 – Dự án Splitwise Redesign (iOS)

# Brief, Function List và Tài liệu tham khảo

## A. Brief dự án

### 1. Bối cảnh

Bản hiện tại: Splitwise iOS là ứng dụng ghi và chia chi phí chung. Bản được chụp trên Mobbin là phiên bản 25.10.1 (tháng 11/2025), gồm 53 flow: đăng ký và đăng nhập, bạn bè, nhóm, thêm khoản chi với nhiều cách chia, quét hóa đơn, số dư và đơn giản hóa nợ, ghi nhận thanh toán, biểu đồ, xuất dữ liệu, nhật ký hoạt động và cài đặt. App Store hiện ở phiên bản 26.12.2, nên các màn hình đã đổi sau bản 25.10.1 cần kiểm chứng.

Yêu cầu cho bản thiết kế mới: Splitwise Redesign sẽ là ứng dụng iOS chia chi phí cho nhóm bạn, bạn cùng nhà và cặp đôi, phục vụ ba nhu cầu chính: biết mình đang nợ hay được nợ bao nhiêu, hiểu con số đó từ đâu ra, và trả đúng người, đúng số tiền.

Đây là dự án concept tự khởi xướng, không liên kết với Splitwise và chưa kiểm thử với người dùng.

### 2. Yêu cầu từ stakeholder

Dự án chưa có stakeholder từ phía Splitwise. Các yêu cầu dưới đây do chủ dự án đặt ra, rút từ case study hiện có. Mong muốn tổng quát: mọi con số về tiền đều phải mở ra được phép tính tạo nên nó, gồm:

- Màn hình nhóm cho thấy số dư được tính từ khoản đã trả trừ phần phải chịu, và mỗi khoản chi làm số dư thay đổi bao nhiêu.
- Màn hình thanh toán giải thích vì sao phải trả người này số tiền này, kể cả khi app đã gộp nợ.
- Form thêm khoản chi cho thấy người trả, người chia và phần của từng người trên một màn hình, kèm số dư trước và sau khi lưu.
- App nói rõ mình chỉ ghi nhận thanh toán, không chuyển tiền, trước khi người dùng xác nhận.
- Phân quyền: mọi thành viên trong nhóm có quyền như nhau với khoản chi. Tính năng Pro cần có nhãn trước khi bấm. Quyền sửa và xóa khoản chi của người khác: Cần kiểm chứng.

Yêu cầu về thương hiệu: không dùng logo hay tài sản của Splitwise như của mình. Bản concept dùng font Archivo, xanh đậm #0B3B33 làm màu chính, xanh #0B7A63 cho số tiền được nhận và cam đậm #BF3F0C cho số tiền đang nợ. Brand guideline chính thức của Splitwise: Cần kiểm chứng, chưa tìm thấy tài liệu công khai.

### 3. Mục tiêu dự án

- Giải quyết việc người dùng thấy số dư nhưng không thấy phép tính. Ví dụ trong bản hiện tại: đầu nhóm ghi được nợ $148, trong khi các dòng tháng 11 cộng lại chỉ ra $90. Phần $58 còn lại đến từ tháng 10, nhưng màn hình không nói điều đó.
- Tăng tỷ lệ người dùng tự giải thích đúng vì sao mình nợ số tiền đang thấy. Mục tiêu đề xuất: ít nhất 4/5 người tham gia usability test làm được. Số liệu ban đầu: Cần kiểm chứng.
- Rút ngắn thời gian tìm ra một khoản chi nhập sai. Số liệu ban đầu: Cần kiểm chứng.
- Giảm nhầm lẫn giữa ghi nhận thanh toán và chuyển tiền thật. Số liệu ban đầu: Cần kiểm chứng.

### 4. Vai trò người dùng

| Vai trò | Mô tả | Cách truy cập |
|---|---|---|
| Thành viên (TV) | Dùng bản miễn phí: tạo nhóm, thêm khoản chi, xem số dư, ghi nhận thanh toán, bình luận. | Đăng nhập bằng email và mật khẩu |
| Người dùng Pro (PRO) | Làm được mọi việc của Thành viên, thêm quét hóa đơn, chia theo món, biểu đồ, tìm khoản chi, quy đổi tiền tệ và cách chia mặc định. | Đăng nhập, có gói Splitwise Pro theo tháng hoặc năm |
| Người được mời (KM) | Được thêm vào nhóm hoặc khoản chi khi chưa có tài khoản, hiển thị là “Invited”. Có thể xem hay sửa gì khi chưa đăng ký: Cần kiểm chứng. | Lời mời qua email hoặc số điện thoại, link mời nhóm, mã QR |

### 5. Phạm vi và ràng buộc

- Nền tảng và kích thước màn hình: iOS, khung thiết kế 393 × 852 pt (iPhone). Bản SwiftUI yêu cầu iOS 17 trở lên.
- Ngôn ngữ giao diện và định dạng ngày tháng: giao diện tiếng Anh, ngày dạng “Nov 14”, tiền dạng $1,234.50. Giao diện tiếng Việt với định dạng 14/11/2025 và đơn vị đồng: Cần kiểm chứng có làm hay không.
- Điều hướng và phân quyền: bản hiện tại có 4 tab Friends, Groups, Activity, Account và nút nổi Add expense. Bản mới tập trung vào ba màn hình Trip, Settle up, Add expense, với nút hành động cố định ở cuối màn hình. Tính năng Pro giữ nguyên phân quyền.
- Đầu vào có sẵn: case study Việt/Anh, prototype web, app SwiftUI dùng dữ liệu mẫu, 53 flow Splitwise iOS trên Mobbin, ảnh tham khảo Buddy, GoHenry, Revolut và KOHO.
- Ngoài phạm vi: Android và web, chuyển tiền thật, kết nối ngân hàng, backend, thay đổi giá và gói Pro.
- Chưa thiết kế, cần làm sau: chia theo phần trăm, theo phần và điều chỉnh; nhiều loại tiền tệ; quét hóa đơn; nhóm trên 4 người; vị trí mới cho Charts, Totals, Whiteboard, Export và ảnh bìa nhóm.
- Thời hạn: Cần kiểm chứng.

## B. Function list

Vai trò viết tắt: TV = Thành viên, PRO = Người dùng Pro, KM = Người được mời. Chức năng ghi TV thì PRO cũng dùng được.

Trạng thái ở đầu mỗi mô tả: **Giữ** là có trong bản hiện tại và chưa đổi; **Đổi** là có trong bản hiện tại và đã thiết kế lại; **Mới** là chỉ có trong bản redesign.

### 1. Đăng ký và đăng nhập

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| AU-01 | Đăng ký tài khoản | **Giữ.** Nhập email và mật khẩu, app báo độ mạnh của mật khẩu ngay dưới ô nhập. Bước sau nhập họ tên và số điện thoại. Lỗi email đã dùng hoặc sai định dạng: Cần kiểm chứng. | KM, TV |
| AU-02 | Chọn tiền tệ mặc định | **Giữ.** Đổi tiền tệ ngay khi đăng ký, có ô tìm kiếm theo mã hoặc tên. | KM, TV |
| AU-03 | Giới thiệu sau đăng ký | **Giữ.** Xem các màn giới thiệu cách app theo dõi số dư, rồi vào tab Friends ở trạng thái trống. | TV |
| AU-04 | Đăng nhập | **Giữ.** Nhập email và mật khẩu, bật hoặc tắt hiện mật khẩu, thấy trạng thái “Logging in…”. Lỗi sai thông tin: Cần kiểm chứng. | TV |
| AU-05 | Quên mật khẩu | **Giữ.** Có liên kết “Forgot your password?” ở màn đăng nhập. Các bước tiếp theo: Cần kiểm chứng. | TV |
| AU-06 | Đăng xuất | **Giữ.** Nút Log out ở cuối tab Account. Có hỏi xác nhận hay không: Cần kiểm chứng. | TV |

### 2. Bạn bè

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| FR-01 | Xem danh sách bạn bè | **Giữ.** Thấy tổng nợ hoặc được nợ, số dư với từng người và phần tách theo nhóm. Trạng thái: chưa có bạn, đã thanh toán hết, chưa có khoản chi, nhiều loại tiền. | TV |
| FR-02 | Thêm bạn | **Giữ.** Chọn từ danh bạ hoặc nhập tên kèm email hay số điện thoại, xem lại trước khi gửi lời mời. | TV |
| FR-03 | Thêm bạn bằng mã QR | **Giữ.** Quét mã của bạn hoặc đưa mã của mình, chia sẻ, sao chép và đổi mã. Có hỏi xác nhận trước khi thêm. | TV |
| FR-04 | Lọc bạn bè | **Giữ.** Lọc theo còn số dư, mình đang nợ, đang nợ mình. App ghi rõ đang lọc và có nút xóa bộ lọc. | TV |
| FR-05 | Xem trang bạn bè | **Giữ.** Xem số dư theo từng nhóm và loại tiền, lịch sử khoản chi chung. Lời mời gửi lỗi có biểu tượng cảnh báo và nút Resend invite. | TV |
| FR-06 | Nhắc thanh toán | **Giữ.** Bấm Remind… để nhắc người đang nợ. Nội dung và kênh gửi: Cần kiểm chứng. | TV |
| FR-07 | Xóa, chặn, báo cáo | **Giữ.** Xóa khỏi danh sách bạn, chặn (ẩn nhóm chung và thông báo) hoặc báo cáo tài khoản. Báo thành công bằng thông báo ngắn. | TV |

### 3. Nhóm

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| GR-01 | Xem danh sách nhóm | **Giữ.** Thấy số dư từng nhóm, mục khoản chi ngoài nhóm và nút Settle up nhanh ở nhóm đang nợ. | TV |
| GR-02 | Tạo nhóm | **Giữ.** Đặt tên, thêm ảnh, chọn loại Trip, Home, Couple hoặc Other. Với Trip có ngày đi và về. | TV |
| GR-03 | Mời thành viên | **Giữ.** Thêm từ danh bạ, bạn bè gần đây hoặc chia sẻ link. Người chưa có tài khoản hiện là Invited. | TV, KM |
| GR-04 | Xem số dư của mình trong nhóm | **Đổi.** Số dư đi kèm phép tính: đã trả trừ phần phải chịu, cộng hoặc trừ các lần thanh toán. Trạng thái: đang nợ, được nợ, đã thanh toán hết. | TV |
| GR-05 | Xem danh sách khoản chi | **Đổi.** Mỗi dòng ghi số tiền làm số dư thay đổi và số dư sau dòng đó, nên cộng được tới số ở đầu trang. Trạng thái trống khi nhóm chưa có khoản chi. | TV |
| GR-06 | Mở nhanh cách chia | **Mới.** Bấm một dòng để mở tại chỗ người trả, tổng tiền và phần của từng người. | TV |
| GR-07 | Xem số dư của mọi người | **Đổi.** Tab Everyone ghi khoản đã trả và phần phải chịu của từng người, kèm lời nhắc tổng số dư bằng 0. Bản hiện tại đặt ở màn Group balances riêng. | TV |
| GR-08 | Bảng ghi chú chung | **Giữ.** Whiteboard để ghi thông tin chung, có cảnh báo không lưu thông tin nhạy cảm. Chưa có vị trí trong bản mới. | TV |

### 4. Khoản chi

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| EX-01 | Thêm khoản chi | **Đổi.** Nhập số tiền, nội dung, người trả và người chia trên cùng một màn hình. Nút lưu bị khóa khi thiếu số tiền hoặc chưa chọn ai, kèm câu nói rõ còn thiếu gì. | TV |
| EX-02 | Xem số dư trước và sau | **Mới.** Khi đang nhập, app hiện số dư hiện tại và số dư sau khi lưu, ví dụ −$95 thành −$59. | TV |
| EX-03 | Chọn người trả | **Đổi.** Chọn ngay trên form thay vì mở màn Choose payer. Bản hiện tại còn cho nhiều người cùng trả, bản mới chưa thiết kế. | TV |
| EX-04 | Chia đều | **Đổi.** Tích người tham gia, thấy ngay phần của từng người. | TV |
| EX-05 | Chia theo số tiền cụ thể | **Đổi.** Nhập số tiền từng người, app báo còn thiếu hoặc thừa bao nhiêu và chỉ cho lưu khi khớp tổng. | TV |
| EX-06 | Chia theo phần trăm, phần, điều chỉnh | **Giữ.** Ba cách chia khác trong Split options. Chưa thiết kế lại. | TV |
| EX-07 | Chọn ngày và lặp lại | **Giữ.** Chọn ngày, đặt lặp hàng tuần, hai tuần, hàng tháng hoặc hàng năm. Khoản lặp có biểu tượng riêng trên form. | TV |
| EX-08 | Chọn nhóm, danh mục, ghi chú | **Giữ.** Gán khoản chi vào nhóm, đổi danh mục và thêm ghi chú. | TV |
| EX-09 | Đổi tiền tệ của khoản chi | **Giữ.** Nhập khoản chi bằng loại tiền khác, số dư mỗi loại tiền hiện riêng. | TV |
| EX-10 | Xem chi tiết khoản chi | **Giữ.** Xem danh mục, ảnh hóa đơn, ngày, người thêm, người sửa, cách chia và xu hướng chi tiêu. | TV |
| EX-11 | Sửa khoản chi | **Giữ.** Sửa mọi thông tin. App tự ghi thay đổi vào phần bình luận, ví dụ số tiền cũ và mới. | TV |
| EX-12 | Xóa và khôi phục | **Giữ.** Khoản đã xóa vẫn mở được với chữ gạch ngang và nút Restore, có hỏi xác nhận trước khi khôi phục. | TV |
| EX-13 | Hoàn tác vừa lưu | **Mới.** Thông báo sau khi lưu có nút Undo trong 6 giây. | TV |
| EX-14 | Bình luận | **Giữ.** Trao đổi trong từng khoản chi hoặc lần thanh toán. | TV |

### 5. Hóa đơn và giao dịch ngân hàng

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| RC-01 | Quét hoặc tải ảnh hóa đơn | **Giữ.** Chụp hoặc chọn ảnh, thấy trạng thái Uploading…, app điền nội dung và số tiền đọc được. Trường hợp không đọc được: Cần kiểm chứng. | PRO |
| RC-02 | Kiểm tra từng món | **Giữ.** Thêm, sửa hoặc vuốt để xóa món; tạm tính và tổng tự cập nhật. | PRO |
| RC-03 | Thêm khoản điều chỉnh | **Giữ.** Thêm tip, thuế, phí dịch vụ, giảm giá hoặc khoản khác, chia theo tỷ lệ phần tạm tính của mỗi người. | PRO |
| RC-04 | Gán món cho người dùng | **Giữ.** Chọn ai dùng món nào, app tính ra phần của từng người. | PRO |
| RC-05 | Nhập giao dịch từ ngân hàng, thẻ | **Giữ.** Kết nối tài khoản để lấy giao dịch gần đây. Ngoài phạm vi redesign. | PRO |

### 6. Số dư và thanh toán

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| BL-01 | Xem khoản cần trả | **Đổi.** Mở Settle up thấy ngay trả ai, bao nhiêu. Có nhiều khoản thì chọn từng khoản. | TV |
| BL-02 | Giải thích số tiền | **Mới.** Mục “How we got $95” liệt kê nợ gốc với từng người và các khoản chi tạo ra nó, cộng ra đúng số phải trả. | TV |
| BL-03 | Đơn giản hóa nợ | **Đổi.** So sánh hai cách ngay trên sơ đồ: ít lần chuyển nhất và nợ gốc, ví dụ 3 so với 6 lần. Bản hiện tại chỉ có công tắc bật/tắt và một video. | TV |
| BL-04 | Ghi nhận thanh toán | **Đổi.** Câu “This records a payment. Send the money first.” nằm trên nút xác nhận, trước khi ghi. Người nhận cũng ghi được khoản đã nhận. | TV |
| BL-05 | Hoàn tác thanh toán vừa ghi | **Mới.** Thông báo sau khi ghi có nút Undo trong 6 giây. | TV |
| BL-06 | Trả một phần | **Giữ.** Bản hiện tại cho sửa số tiền khi ghi nhận. Bản mới chưa thiết kế. | TV |
| BL-07 | Xem, sửa, xóa lần thanh toán | **Giữ.** Trang chi tiết có sửa, xóa, bình luận và dòng “No money has been moved.” | TV |

### 7. Thống kê, tìm kiếm và xuất dữ liệu

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| ST-01 | Xem tổng chi của nhóm | **Giữ.** Totals cho biết tổng chi và phần của mình, theo toàn thời gian hoặc theo tháng. Có trang giải thích thuật ngữ. | TV |
| ST-02 | Xem số liệu bổ sung | **Giữ.** Đã trả hộ, đã thanh toán, đã nhận và thay đổi số dư. Đây là nơi có đủ phép tính ra $148, nhưng nằm trong phần Pro. | PRO |
| ST-03 | Xem biểu đồ | **Giữ.** Biểu đồ theo danh mục hoặc theo thời gian, lọc theo nhóm, thành viên và khoảng thời gian. Trạng thái trống khi không có khoản chi. | PRO |
| ST-04 | Tìm khoản chi | **Giữ.** Gõ từ khóa để tìm trong toàn bộ lịch sử. Trạng thái không có kết quả: Cần kiểm chứng. | PRO |
| ST-05 | Xuất dữ liệu | **Giữ.** Nút Export trong trang nhóm. App Store ghi có xuất CSV. | TV |
| ST-06 | Quy đổi tiền tệ | **Giữ.** Quy số dư nhiều loại tiền về một loại. | PRO |

### 8. Hoạt động

| Mã | Chức năng | Mô tả | Vai trò |
|---|---|---|---|
| AC-01 | Xem nhật ký hoạt động | **Giữ.** Xem ai đã thêm, sửa, xóa khoản chi, ghi nhận thanh toán hoặc thêm thành viên, kèm ảnh hưởng tới số tiền của mình. Khoản đã xóa hiện chữ gạch ngang. | TV |
| AC-02 | Mở từ nhật ký | **Giữ.** Bấm một mục để mở chi tiết khoản chi, kể cả khoản đã xóa. | TV |

### 9. Cài đặt

| Mã | Mục | Chức năng | Mô tả | Vai trò |
|---|---|---|---|---|
| SE-G1 | Nhóm | Sửa thông tin nhóm | **Giữ.** Đổi tên, ảnh, loại nhóm và ngày. | TV |
| SE-G2 | Nhóm | Quản lý thành viên | **Giữ.** Thêm, mời bằng link, xóa thành viên sau khi xác nhận. | TV |
| SE-G3 | Nhóm | Bật/tắt đơn giản hóa nợ | **Đổi.** Có trong cài đặt nhóm ở bản hiện tại. Bản mới cho xem và so sánh trong Settle up. | TV |
| SE-G4 | Nhóm | Cách chia mặc định | **Giữ.** Đặt cách chia theo phần trăm hoặc phần cho khoản chi mới, chỉ áp dụng cho mình. | PRO |
| SE-G5 | Nhóm | Nhắc thanh toán định kỳ | **Giữ.** Với nhóm Home, nhắc cả nhóm theo tuần hoặc theo ngày trong tháng. | PRO |
| SE-G6 | Nhóm | Cảnh báo số dư | **Giữ.** Với nhóm Couple, báo khi số dư của ai đó chạm mức đã đặt. | PRO |
| SE-G7 | Nhóm | Rời hoặc xóa nhóm | **Giữ.** Không rời được khi còn nợ, app ghi rõ lý do dưới nút. | TV |
| SE-A1 | Tài khoản | Sửa hồ sơ | **Giữ.** Đổi tên, ảnh, email, số điện thoại, mật khẩu, múi giờ, tiền tệ và ngôn ngữ. | TV |
| SE-A2 | Tài khoản | Quyền riêng tư | **Giữ.** Cho phép hoặc không cho app gợi ý mình với người khác, quản lý danh sách chặn. | TV |
| SE-A3 | Tài khoản | Đóng tài khoản | **Giữ.** Nút Close your account. Các bước xác nhận: Cần kiểm chứng. | TV |
| SE-N1 | Thông báo | Chọn loại thông báo | **Giữ.** Bật hoặc tắt push và email cho từng loại: nhóm và bạn bè, khoản chi, tin tức. Phải bấm Save changes để lưu. | TV |
| SE-S1 | Bảo mật | Bảo mật ứng dụng | **Giữ.** Có mục Security trong tab Account. Nội dung bên trong: Cần kiểm chứng. | TV |
| SE-P1 | Gói Pro | Đăng ký Pro | **Giữ.** So sánh gói tháng và gói năm, mua hoặc khôi phục giao dịch. Giá và giới hạn bản miễn phí hiện nay: Cần kiểm chứng. | TV |

## C. Tài liệu tham khảo

### 1. UX/UI Audit Checklist

Audit bản Splitwise iOS 25.10.1 qua ảnh chụp trên Mobbin. Kết quả ghi theo bốn mức: **Đạt / Có vấn đề / Chưa đủ dữ liệu / Không áp dụng**. Ô chưa tick là việc chưa làm.

#### 1. Xác định mục tiêu và phạm vi

- [x] Làm rõ mục tiêu sản phẩm, người dùng chính và nhu cầu của họ. **Chưa đủ dữ liệu:** mới dựa trên sản phẩm, chưa phỏng vấn.
- [x] Chốt tính năng, nền tảng và luồng cần audit. **Đạt:** iOS, ba luồng xem số dư, thanh toán, thêm khoản chi.
- [ ] Thu thập phản hồi, dữ liệu sử dụng và chỉ số hiện tại. **Chưa đủ dữ liệu:** không có analytics và phỏng vấn người dùng.

#### 2. Rà soát user flow

- [x] Đi qua các nhiệm vụ chính từ đầu đến cuối. **Đạt:** xem đủ 53 flow trên Mobbin qua ảnh, chưa thao tác trên app thật.
- [x] Xác định bước thừa, thao tác lặp và điểm dễ gây bối rối hoặc bỏ cuộc. **Có vấn đề:** xem UX-01 đến UX-04.
- [ ] Kiểm tra cả luồng thành công, lỗi, hủy và quay lại. **Chưa đủ dữ liệu:** Mobbin gần như chỉ có luồng thành công.

#### 3. Kiểm tra trải nghiệm

- [x] **Trạng thái:** Có vấn đề. App có trạng thái đang tải và thông báo sau khi lưu, nhưng số dư không cho biết đang tính trên khoảng thời gian nào (UX-01).
- [x] **Dễ hiểu:** Có vấn đề. “Simplify debts” và “split unequally” không nói kết quả là gì (UX-02, UX-03).
- [x] **Kiểm soát:** Đạt. Khoản chi đã xóa khôi phục được và có lịch sử thay đổi.
- [x] **Nhất quán:** Có vấn đề. Account settings và Notification settings dùng kiểu nút, màu và ô chọn khác phần còn lại (UX-07).
- [x] **Ngăn lỗi:** Có vấn đề. App chỉ nói “No money has been moved” sau khi đã ghi thanh toán (UX-04).
- [x] **Dễ nhận biết:** Có vấn đề. Phải nhớ và cộng nhiều khoản để hiểu số dư (UX-01).
- [x] **Hiệu quả:** Có vấn đề. Đổi người trả và cách chia phải qua hai đến ba màn hình (UX-03).
- [x] **Tối giản:** Có vấn đề. Nút nổi Add expense che số tiền trong danh sách (UX-05).
- [ ] **Khắc phục lỗi:** Chưa đủ dữ liệu.
- [x] **Trợ giúp:** Có vấn đề. Totals có trang giải thích thuật ngữ, còn Simplify debts chỉ có video (UX-02).
- [x] **Accessibility:** Có vấn đề. Chữ trắng trên nút Add expense đạt khoảng 3:1, dưới mức 4,5:1 của WCAG AA; icon thông báo chỉ khác nhau bằng màu (UX-06). Screen reader và phóng chữ: Chưa đủ dữ liệu.
- [x] **Visual & content:** Có vấn đề. “You received $10.00” dùng cùng màu cam với “You owe” (UX-06).

#### 4. Ghi nhận và ưu tiên vấn đề

- [x] Mỗi vấn đề có vị trí, bằng chứng và ảnh hưởng đến người dùng. **Đạt:** ghi trong báo cáo ở mục 3. Ảnh hưởng là suy luận, chưa đo với người dùng.
- [x] Phân loại Critical, Major, Minor. **Đạt.**
- [x] Đề xuất cách sửa cụ thể; ưu tiên theo mức ảnh hưởng và công sức. **Đạt.**

#### 5. Thống nhất và kiểm chứng

- [x] Tổng hợp phát hiện chính, khuyến nghị và giới hạn của audit. **Đạt.**
- [ ] Thống nhất với team việc cần sửa, người phụ trách và tiêu chí hoàn thành. **Chưa đủ dữ liệu.**
- [ ] Kiểm thử lại sau thay đổi, so sánh với chỉ số ban đầu nếu có. **Chưa đủ dữ liệu:** chưa có usability test.

**Tham khảo:** [Quy trình UX audit 5 bước của Eleken](https://www.eleken.co/blog-posts/how-to-conduct-a-ux-audit-5-essential-steps).

### 2. UX/UI Audit Example

**Tham khảo:** [figma.com/design/mlmnfXYO147R87m7KC3xai/Shared-Documents](https://www.figma.com/design/mlmnfXYO147R87m7KC3xai/Shared-Documents?node-id=1-906&t=nqDcLFm62KSUV18G-4)

### 3. UX/UI Audit Report

#### 1. Tổng quan

- **Dự án / Phiên bản:** Splitwise iOS 25.10.1, theo ảnh chụp trên Mobbin.
- **Ngày audit / Người thực hiện:** 25/12/2026 / Chủ dự án, soạn cùng Claude.
- **Mục tiêu:** Làm rõ vì sao người dùng thấy số dư mà khó hiểu nó từ đâu ra.
- **Phạm vi:** Thành viên nhóm; luồng xem số dư, thanh toán, thêm khoản chi và cài đặt thông báo trên iOS. Không đánh giá Android, web và chất lượng quét hóa đơn.
- **Phương pháp & dữ liệu:** Heuristic review trên 53 flow Mobbin, xem ngày 25/12/2026. Độ tương phản đo từ màu trong ảnh chụp nên là số gần đúng.
- **Giới hạn:** Không thao tác trên app thật, không có analytics, chưa kiểm thử với người dùng. App Store đã lên bản 26.12.2 nên cần kiểm tra lại từng vấn đề trên bản mới.

#### 2. Tóm tắt kết quả

- **Nhận định chính:** Splitwise tính đúng và ghi đủ lịch sử, nhưng tách con số khỏi phép tính. Người dùng phải tự cộng, xem video hoặc mở phần Pro để hiểu.
- **Vấn đề nổi bật:** Số dư nhóm không cho thấy cách tính (UX-01); đơn giản hóa nợ không giải thích vì sao trả người này (UX-02); app nói mình không chuyển tiền quá muộn (UX-04).
- **Điểm nên giữ:** Khôi phục khoản đã xóa, lịch sử thay đổi trong khoản chi, trang giải thích thuật ngữ ở Totals, lý do hiện ngay dưới nút Leave group bị khóa.
- **Hành động ưu tiên:** Sửa UX-01 trước, vì số dư là lý do người dùng mở app và mọi luồng khác đều dựa vào nó.

#### 3. Chi tiết phát hiện

##### UX-01 — Số dư nhóm không cho thấy cách tính

- **Vị trí:** Xem số dư → [Group detail](https://mobbin.com/flows/61b649dd-8997-40ff-bff5-4db8e0142180); ảnh hưởng mọi thành viên.
- **Vấn đề:** Đầu trang ghi “Sam L. owes you $148.00” mà không ghi khoảng thời gian hay cách tính. Chưa đáp ứng tiêu chí Dễ nhận biết.
- **Bằng chứng:** Các dòng tháng 11 cộng lại ra $90. Màn [Totals](https://mobbin.com/flows/b707e031-3411-4031-83f9-bcd7ab239efd) xác nhận: riêng tháng 11 thay đổi $90 (trả $375, phần mình $275, đã nhận $10), còn toàn thời gian là $148 ($637 − $479 − $10). Các số này nằm trong phần Additional stats của Pro.
- **Tác động:** Người dùng tự cộng sẽ ra số khác và có thể nghĩ app tính sai.
- **Mức độ:** Major — Gây nhầm lẫn ở nhiệm vụ chính nhưng không chặn.
- **Đề xuất:** Đặt phép tính đã trả trừ phần phải chịu ngay dưới số dư, thêm số dư sau mỗi dòng (GR-04, GR-05).
- **Kiểm chứng:** Hỏi 5 người “vì sao bạn nợ số này?”; đạt khi ít nhất 4 người giải thích đúng.

##### UX-02 — Đơn giản hóa nợ không giải thích kết quả

- **Vị trí:** Thanh toán → [Group balances](https://mobbin.com/flows/d12d2ff4-5576-4a34-ae8c-9ace8b28ecac) và [Turning on simplify debts](https://mobbin.com/flows/8a55dc03-edd3-4b0c-88a2-00372f66ed5d); ảnh hưởng nhóm từ 3 người.
- **Vấn đề:** Màn hình chỉ có dòng bật/tắt và ảnh thu nhỏ của video. Chưa đáp ứng tiêu chí Dễ hiểu và Trợ giúp.
- **Bằng chứng:** Dòng “Simplify debts is turned on in this group.” không cho biết khoản nợ nào đã gộp vào đâu.
- **Tác động:** Người dùng có thể được yêu cầu trả cho người mình không vay mà không hiểu lý do.
- **Mức độ:** Major — Dễ gây tranh cãi trong nhóm.
- **Đề xuất:** Liệt kê nợ gốc cộng ra số phải trả và cho so sánh hai cách chuyển tiền (BL-02, BL-03).
- **Kiểm chứng:** Người tham gia nói đúng vì sao trả Khoa $95 thay vì $106.

##### UX-03 — Cách chia nằm khuất sau nhiều màn hình

- **Vị trí:** Thêm khoản chi → [Editing split options](https://mobbin.com/flows/c539ec1a-b25e-46d0-bfad-4fbb01d514c2) và [Changing payer](https://mobbin.com/flows/652a4440-9c34-44fc-9cd4-fcbdcabf86cb).
- **Vấn đề:** Form chỉ ghi “Paid by you and split unequally”, không ghi phần của từng người. Chưa đáp ứng tiêu chí Hiệu quả và Dễ nhận biết.
- **Bằng chứng:** Đổi cách chia phải qua Expense details, More options rồi Split options. Quay lại form thì không thấy số tiền vừa chia.
- **Tác động:** Dễ lưu sai người trả hoặc sai phần mà không nhận ra.
- **Mức độ:** Major — Làm chậm nhiệm vụ thường xuyên nhất.
- **Đề xuất:** Đưa người trả, người chia và từng phần lên một màn hình, kèm số dư trước và sau (EX-01 đến EX-05).
- **Kiểm chứng:** Đo thời gian và số lỗi khi thêm một khoản chia không đều, so với bản hiện tại.

##### UX-04 — App nói mình không chuyển tiền quá muộn

- **Vị trí:** Thanh toán → [Recording a payment](https://mobbin.com/flows/b4fc54bb-498a-4a9f-803c-dbd6f270ffaf).
- **Vấn đề:** Câu giải thích chỉ có ở trang chi tiết sau khi đã lưu. Chưa đáp ứng tiêu chí Ngăn lỗi.
- **Bằng chứng:** Màn Record a payment chỉ ghi “You paid John D.” và số tiền. Dòng “No money has been moved” xuất hiện sau đó.
- **Tác động:** Người mới có thể tưởng đã trả tiền xong, còn người nhận thấy nợ biến mất khi chưa nhận được gì.
- **Mức độ:** Major — Sai lệch về tiền giữa hai người.
- **Đề xuất:** Đặt câu này ngay trên nút xác nhận và thêm Undo (BL-04, BL-05).
- **Kiểm chứng:** Trước khi bấm, hỏi “bấm xong thì tiền ở đâu?”; đạt khi mọi người trả lời đúng.

##### UX-05 — Nút nổi và thông báo che nội dung

- **Vị trí:** Các tab chính và cài đặt → [Group detail](https://mobbin.com/flows/61b649dd-8997-40ff-bff5-4db8e0142180), [Removing a friend](https://mobbin.com/flows/52b3337d-871c-46c5-a9a5-bcb3991efa0c), [Blocking a user](https://mobbin.com/flows/5b0ff69d-a53c-4f63-b862-c467983f4701).
- **Vấn đề:** Nút Add expense nằm đè lên danh sách; thông báo ngắn đè lên nút khác. Chưa đáp ứng tiêu chí Tối giản.
- **Bằng chứng:** Nút che số $140.00 của khoản Hotel. Thông báo “Group member removed” che Leave group; thông báo chặn người dùng che nút Add expense.
- **Tác động:** Không đọc được số tiền nếu không cuộn, dễ bấm nhầm.
- **Mức độ:** Minor — Cuộn là xem được.
- **Đề xuất:** Đặt hành động vào thanh cố định cuối màn hình, thông báo nằm phía trên thanh đó.
- **Kiểm chứng:** Kiểm tra không có nội dung nào bị che ở vị trí cuối danh sách.

##### UX-06 — Màu sắc truyền đạt sai hoặc không đủ rõ

- **Vị trí:** [Activity](https://mobbin.com/flows/0d4a31a9-47ea-4e71-9c50-8232921e5894), nút Add expense, [Customizing notifications](https://mobbin.com/flows/95eab910-eebc-4880-8c6a-3f122be8a91c).
- **Vấn đề:** Tiền nhận được dùng màu của tiền nợ; trạng thái bật/tắt thông báo chỉ khác nhau ở đen và xám. Chưa đáp ứng tiêu chí Accessibility.
- **Bằng chứng:** “You received $10.00” cùng màu cam với “You owe $200.00”. Chữ trắng trên nút Add expense khoảng 3:1, trên nút Save changes màu cam khoảng 3:1.
- **Tác động:** Dễ hiểu nhầm chiều của tiền; người nhìn kém khó đọc và khó biết thông báo nào đang bật.
- **Mức độ:** Minor — Có chữ đi kèm số tiền. Riêng phần cài đặt thông báo cần test với người dùng screen reader.
- **Đề xuất:** Dùng dấu cộng, trừ kèm màu; tăng tương phản lên ít nhất 4,5:1; đổi icon thông báo thành công tắc có nhãn Push và Email.
- **Kiểm chứng:** Đo lại tương phản trên màu thật và thử với VoiceOver.

##### UX-07 — Màn cài đặt lạc khỏi phần còn lại của app

- **Vị trí:** Tài khoản → [Account settings](https://mobbin.com/flows/b65cd9e6-5d92-412e-b897-0a59f06b0b6b).
- **Vấn đề:** Nút, ô chọn và liên kết theo kiểu trang web cũ. Chưa đáp ứng tiêu chí Nhất quán.
- **Bằng chứng:** Nút lưu màu cam ở cuối trang, liên kết màu xanh dương, trong khi các màn khác dùng xanh lá và nút ở góc trên phải.
- **Tác động:** Người dùng có thể rời trang mà quên bấm lưu.
- **Mức độ:** Minor — Ít khi dùng tới.
- **Đề xuất:** Dùng cùng bộ component với app và tự lưu khi đổi công tắc.
- **Kiểm chứng:** Người tham gia tắt được một loại thông báo và biết thay đổi đã lưu.

#### 4. Danh sách ưu tiên

| **Mã issue** | **Mức độ** | **Hành động đề xuất** | **Effort** | **Thứ tự ưu tiên** |
|---|---|---|---|---|
| UX-01 | Major | Hiện phép tính dưới số dư, thêm số dư sau mỗi dòng | Vừa | 1 |
| UX-04 | Major | Nói rõ chỉ ghi nhận trước khi xác nhận, thêm Undo | Nhỏ | 2 |
| UX-02 | Major | Giải thích khoản trả bằng nợ gốc, so sánh hai cách | Lớn | 3 |
| UX-03 | Major | Gộp người trả, người chia và từng phần vào một màn hình | Lớn | 4 |
| UX-06 | Minor | Sửa màu tiền nhận, tương phản và công tắc thông báo | Nhỏ | 5 |
| UX-05 | Minor | Thay nút nổi bằng thanh hành động cố định | Nhỏ | 6 |
| UX-07 | Minor | Thiết kế lại màn cài đặt theo component chung | Vừa | 7 |

UX-04 xếp trên UX-02 vì sửa nhanh mà tránh được nhầm lẫn về tiền.

#### 5. Kế hoạch hành động

| **Issue / Hành động** | **Phụ trách** | **Thời hạn** | **Trạng thái** | **Tiêu chí hoàn thành** |
|---|---|---|---|---|
| UX-01 đến UX-04: ba màn hình chính | Chủ dự án | Cần kiểm chứng | Cần kiểm chứng | Đã có trong prototype; đạt tiêu chí kiểm chứng của từng issue |
| UX-05: thanh hành động cố định | Chủ dự án | Cần kiểm chứng | Cần kiểm chứng | Đã có trong prototype; không nội dung nào bị che |
| UX-06: màu, tương phản, công tắc | Chủ dự án | Cần kiểm chứng | Đề xuất | Tương phản từ 4,5:1; bật/tắt có nhãn |
| UX-07: màn cài đặt | Chủ dự án | Cần kiểm chứng | Đề xuất | Dùng component chung, tự lưu |
| Usability test với 5 người | Chủ dự án | Cần kiểm chứng | Đề xuất | Có kết quả cho UX-01 đến UX-04 |

- **Quyết định cần thống nhất:** Thời hạn; có làm giao diện tiếng Việt hay không; tuần tới thiết kế thêm phần chưa có hay kiểm thử ba màn hình hiện tại trước.
- **Đánh giá lại:** Sau usability test đầu tiên, so sánh số người giải thích đúng số dư và thời gian thêm khoản chi giữa bản hiện tại và prototype.

**Tham khảo:** [Eleken — UX Audit Report Examples](https://www.eleken.co/blog-posts/top-three-ux-audit-report-examples-and-how-to-pick-the-right-one).
