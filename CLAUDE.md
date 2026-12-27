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

- Chỉ làm mới giao diện, không đổi brand identity của Splitwise: giữ icon, tên app và màu gốc. (Hoi yêu cầu ngày 2026-12-27)
- Look B, Trip line (chốt ngày 2026-12-25): khối đậm có số dư lớn và biểu đồ bậc thang, thẻ khoản chi theo ngày.
- Font: Plus Jakarta Sans. Màu: đúng màu thương hiệu của app Splitwise gốc (Hoi yêu cầu ngày 2026-12-26): khối số dư, link và icon #147965; nút chính và mục đang chọn #1D856B; Settle up màu cam #EC5600, chữ trắng 19 pt Bold; chữ màu than #373B3E; tím #7B46B8 chỉ dùng cho Pro. Token trong `docs/tuan-3-font-va-mau.md`.
- Icon: không để mỗi icon một màu. Mọi ô icon (nhóm, danh mục, thanh toán) dùng chung icon đặc màu #147965 trên ô #CCF0E8. (Hoi yêu cầu ngày 2026-12-26)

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
