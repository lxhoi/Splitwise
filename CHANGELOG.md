# Nhật ký thay đổi

Mỗi thay đổi trong dự án được ghi vào đây, mới nhất ở trên, trong cùng commit với thay đổi đó.

## 2026-12-25

### Thêm

- Tài liệu Tuần 1 `docs/tuan-1-brief-function-list.md`: brief, function list và UX audit cho dự án redesign, dựa trên 53 flow Splitwise iOS trên Mobbin. Cùng nội dung được đặt trong file Figma SplitWise, gồm 4 frame “Tuần 1”.
- Bản xem thử trên Mac trong `ios/MacPreview`: chạy app SwiftUI trong khung iPhone 393 × 852 pt, build bằng `ios/MacPreview/build.sh`, không cần Xcode.
- File `CHANGELOG.md` để ghi lại mọi thay đổi của dự án.
- App SwiftUI trong `ios/` với ba màn hình: chuyến đi, thanh toán và thêm khoản chi. App dùng dữ liệu mẫu, không có backend.
- Swift package `ios/TripLedger` chứa phần tính tiền, chuyển từ `prototype/engine.js`, kèm test.
- Case study tiếng Việt và tiếng Anh, prototype web bấm được và test cho phần tính tiền.
