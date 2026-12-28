# Tuần 4: Kịch bản trình bày case study

Tổng 15 phút: 11 phút nói và 4 phút hỏi đáp. Đây là bản nháp, chưa tập và chưa bấm giờ. Lời nói viết theo văn nói, nên đọc thành tiếng rồi sửa cho giống giọng của mình.

## 1. Lời nói theo slide

### Mở đầu: 1 phút

**Slide 1. $148 này ở đâu ra? (30 giây)**

Chào anh chị. Hôm nay tôi trình bày bản thiết kế lại Splitwise cho iOS. Splitwise là app chia tiền nhóm. App tính đúng, nhưng khi bạn hỏi “sao tôi nợ số này”, app không trả lời ngay được. Dự án của tôi xoay quanh đúng câu hỏi đó.

**Slide 2. Dự án trong một phút (30 giây)**

Đây là concept tự khởi xướng, không liên kết với Splitwise. Tôi thiết kế, có mentor hướng dẫn, và dùng AI để làm nhanh một số phần. Tôi sẽ nói rõ AI làm phần nào. Dự án có thiết kế và prototype chạy được, nhưng chưa có người dùng thử.

### Bối cảnh và vấn đề: 2 phút

**Slide 3. Cộng cả màn hình chỉ được $90 (1 phút)**

Đây là một màn hình nhóm thật. Đầu trang ghi $148. Tôi cộng mọi dòng tháng 11 thì được $90. $58 còn lại là của tháng trước, nhưng màn hình không nói. Vậy app đúng, còn người dùng thì tưởng app sai.

**Slide 4. Bốn câu hỏi không có câu trả lời tại chỗ (1 phút)**

Tôi audit 65 flow và ghi được 11 vấn đề. Bốn vấn đề lớn có chung một gốc: con số nằm một nơi, lý do nằm nơi khác. Vì sao nợ số này, vì sao trả người này, chia thế này đúng chưa, và tiền đã chuyển chưa.

### Quá trình khám phá: 3 phút

**Slide 5. Bảy app khác trả lời thế nào (1 phút)**

Tôi xem 7 app có chia tiền, đều trên 4,7 sao. Buddy cho thấy phép tính bằng số thật. Vipps đặt lời giải thích đúng lúc sắp trả. Nhưng tôi chưa thấy app nào vừa dùng số thật, vừa chỉ ra từng khoản chi.

**Slide 6. Một nguyên tắc (1 phút)**

Từ đó tôi chỉ giữ một nguyên tắc: mọi con số về tiền phải mở ra được phép tính tạo nên nó, đúng lúc người dùng cần tin nó. Nguyên tắc này cũng đổi IA: phần gộp nợ chuyển từ cài đặt nhóm sang Settle up. IA vẫn là giả thuyết, vì tôi chưa chạy card sorting với người thật.

**Slide 7. AI vẽ nhanh, và sai đúng chỗ quan trọng (1 phút)**

Tôi dùng AI vẽ wireframe rồi tự chấm theo checklist, ra 13 lỗi. Lỗi đáng nhớ nhất: phép tính cộng ra $103 thay vì $95, ngay trên màn hình dùng để chứng minh con số. Nhìn thì rất hợp lý, cộng lại mới thấy sai.

### Giải pháp thiết kế: 4 phút

**Slide 8. Mỗi khoản chi là một bậc (1 phút 15 giây)**

Quyết định đầu tiên. Đầu trang là một phép trừ: đã trả $114, trừ phần của mình $209. Mỗi bậc bên dưới là số dư sau một khoản chi; dưới vạch chấm là đang nợ. Đề xuất đầu của dự án là một bản giống sao kê, dò từng dòng dễ hơn. Hướng được chọn là các bậc. Chiếc vali cũng kể chuyện này: 4 người thì cắt làm 4, trả hết thì khép lại. Cái giá là nhóm nhiều hơn 12 khoản phải gộp theo ngày.

**Slide 9. Vì sao $106 thành $95 (1 phút)**

Bạn nợ Khoa $106, nhưng chỉ phải trả $95. Bản cũ giải thích bằng video. Bản mới dùng chính các khoản nợ của bạn: trừ $8 Mai nợ bạn, trừ $3 Linh nợ bạn. Muốn so sánh thì bấm tab: 3 lần trả hoặc 6 lần. Tôi từng vẽ sơ đồ cho phần này, hai bản đều rối nên bỏ.

**Slide 10. Thấy số dư mới trước khi lưu (1 phút)**

Khi thêm khoản chi, phần của từng người và số dư sau khi lưu hiện ngay trên form. −$95 thành −$59. Tôi bỏ hàng biểu tượng năm cách chia, vì biểu tượng không có tên thì phải bấm thử mới biết.

**Slide 11. Trường hợp khó mới là phần chính (45 giây)**

Hai người cùng ghi một lần trả. Có khoản mới khi bạn đang xem số tiền. Người nhận chưa nhận được tiền. Mỗi trường hợp đều nói rõ số dư sẽ ra sao trước khi bấm.

### Kết quả và bài học: 1 phút

**Slide 12. Có gì, chưa biết gì (1 phút)**

Tôi có 45 màn hình, design system và prototype. Phần tính tiền đã qua test tự động với 300 nhóm ngẫu nhiên. Điều tôi chưa biết là người dùng có hiểu nhanh hơn không. Nếu làm lại, tôi sẽ thử với 5 người trước khi làm lại phần nhìn.

## 2. Hỏi đáp: 4 phút

| **Câu hỏi có thể gặp** | **Ý trả lời** |
|---|---|
| Làm sao biết đây là vấn đề thật, không phải ý thích của bạn? | Bằng chứng là chính màn hình: các dòng cộng ra $90, đầu trang ghi $148. Tôi biết giao diện thiếu gì, nhưng chưa biết bao nhiêu người gặp. Cần thử với người dùng. |
| Chưa có người dùng thử thì kết luận được gì? | Chỉ kết luận được là phép tính đúng và giao diện đủ trường hợp. Bước tiếp theo: 5 người dùng cả hai bản, hỏi “vì sao bạn nợ số này?”, mục tiêu ít nhất 4 người trả lời đúng. |
| Vì sao không chọn bản giống sao kê? | Sao kê dò từng dòng dễ hơn với nhóm nhiều khoản. Trip line cho thấy số dư lên xuống ngay từ đầu trang. Danh sách bên dưới vẫn ghi số dư sau mỗi khoản, nên vẫn dò được. |
| Nhóm có 200 khoản chi thì Trip line ra sao? | Gộp theo ngày hoặc tuần, giữ tối đa khoảng 12 bậc. Danh sách có dòng Earlier để tổng luôn khớp. Phần gộp theo tuần chưa thiết kế. |
| Thêm nhiều chữ thế này có làm chậm người chỉ muốn trả nhanh? | Nút “Pay Khoa $95.00” luôn ghim ở đáy, bấm ngay được mà không cần đọc phần giải thích. Cần đo thời gian khi thử. |
| Vì sao không để app chuyển tiền luôn? | Ngoài phạm vi: cần ngân hàng và khác nhau theo quốc gia. Tôi giữ mô hình hiện tại và sửa chỗ gây hiểu nhầm. |
| AI làm bao nhiêu phần? | AI hỗ trợ audit, wireframe, dựng Figma và viết code. Phần của tôi là chọn hướng, đặt quy định, đánh giá và yêu cầu làm lại. Ví dụ: 13 lỗi của wireframe v1, và cả giao diện phải làm lại vì chưa có tính cách. |
| Vì sao giữ màu của Splitwise mà không làm mới? | Dự án giữ nhận diện thương hiệu để người dùng cũ vẫn nhận ra app. Tôi đã thử bảng xanh dương rồi quay lại màu gốc. Cái giá là xanh lá có hai nghĩa, nên số tiền luôn có dấu hoặc chữ đi kèm. |
| Hình minh hoạ nhiều thế có làm rối phần số không? | Hình mang thông tin: số mảnh là số người, khe hở là còn nợ. Bản trước đúng là lấn phần số, nên bản này bỏ khối màu và viền đậm, chỉ giữ hình trên nền trắng. Chữ và số vẫn nói đủ. Tôi chưa biết người dùng có tự hiểu ý này không, nên sẽ hỏi khi thử. |
| Có thêm hai tuần thì bạn làm gì? | Thử với 5 người, chạy card sorting 15 người, rồi mới thiết kế chia theo phần trăm và nhiều loại tiền. |

## 3. Trước buổi mock interview

- [ ] Đọc thành tiếng, sửa câu nào không giống cách mình nói.
- [ ] Bấm giờ ít nhất ba lần, ghi thời gian từng phần.
- [ ] Kiểm tra lại đoạn nói về vai trò của mình và phần AI làm.
- [ ] Mở sẵn file Figma và prototype để cho xem khi được hỏi.
- [ ] Sau buổi mock interview, ghi góp ý của mentor vào đây và sửa slide.
