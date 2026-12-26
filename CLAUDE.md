# Quy định làm việc cho dự án Splitwise Redesign

Quy định Hoi đã đặt và quy ước rút từ tài liệu mẫu của dự án. Khi có quy định mới, thêm vào file này và ghi vào `CHANGELOG.md`.

## Lưu thay đổi

- Ghi mọi thay đổi vào `CHANGELOG.md`, bằng tiếng Việt, mục mới nhất ở trên.
- Tự commit và push lên `main` với mọi thay đổi, không cần hỏi lại.
- Khi thấy một yêu cầu là quy định dùng lâu dài, cập nhật vào file này hoặc vào skill.

## Chạy app

- Chỉ mở app trên iOS Simulator, không mở bản khung iPhone trên Mac (`ios/MacPreview`). (Hoi yêu cầu ngày 2026-12-26)

## Tham khảo

- Dùng Mobbin để tìm mẫu tham khảo.
- Chỉ tham khảo app có điểm App Store trên 4 sao. Ghi điểm, quốc gia và ngày tra.
- Ghi nguồn rõ ràng: mỗi nhận định về app khác có link tới đúng flow, màn hình hoặc trang đã xem.

## Độ chính xác (theo tài liệu mẫu)

- Thông tin chưa xác minh ghi "Cần kiểm chứng". Không tự tạo kết quả phỏng vấn, card sorting hay ý kiến stakeholder.

## Format trong Figma

- Card sorting: danh sách thẻ có mã (CS-02), thẻ xếp theo nhóm (CS-04), rồi tổng hợp thành IA (CS-05). Trong IA, mỗi module một tông màu, đậm ở cấp trên và nhạt dần ở cấp dưới.
- User flow: vẽ dạng swimlane, mỗi làn một vai, làn Hệ thống ở trên cùng, có dải chặng ở đầu sơ đồ.

## Hướng thị giác đã chốt

- Look B, Trip line (chốt ngày 2026-12-25): khối đậm có số dư lớn và biểu đồ bậc thang, thẻ khoản chi theo ngày.
- Font và màu (đổi theo yêu cầu của Hoi ngày 2026-12-26): Plus Jakarta Sans; khối xanh dương #2146D0, chữ và nút chính navy #121A33, nút Settle up và nút chính trên nền xanh màu vàng #FFD15C; xanh lá và đỏ chỉ dùng cho tiền. Token trong `docs/tuan-3-font-va-mau.md`.
- Icon: không để mỗi icon một màu. Mọi ô icon (nhóm, danh mục, thanh toán) dùng chung icon đặc màu xanh dương #2146D0 trên ô xanh nhạt #E6ECFC. (Hoi yêu cầu ngày 2026-12-26)

## Design system

- Nền là Ant Design System v6 của mentor, tùy biến theo Look B. Màn hình mới dùng component, variables và styles ở section “Tuần 3” trong Figma; component phát sinh thì thêm vào đó.
- Tên màn hình: Mã chức năng / Màn hình / Trạng thái, ví dụ `GR-04 / Group / Empty`.
- Mỗi section có nhãn tiến độ. Chỉ gắn Done khi đạt đủ DoD và mentor đã review.
- Wireframe do AI tạo: giữ bản đầu, đánh giá theo checklist, ghi lại lỗi đã sửa.

## Nơi lưu

- Tài liệu từng tuần: `docs/tuan-<số>-*.md`, và cùng nội dung trong file Figma của dự án.
- File Figma không tạo thêm được trang. Mọi tuần nằm chung một trang, mỗi tuần một section xếp từ trên xuống. (Hoi yêu cầu ngày 2026-12-26)
- Màn hình chụp từ prototype nằm ở một trang riêng, không trộn với màn hình thiết kế.
- Repo để công khai, nên không đưa thông tin cá nhân vào repo.
