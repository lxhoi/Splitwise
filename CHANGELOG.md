# Nhật ký thay đổi

Mỗi thay đổi trong dự án được ghi vào đây, mới nhất ở trên, trong cùng commit với thay đổi đó.

## 2026-12-28

### Thêm

- Ba animation theo yêu cầu của Hoi: pizza ở số dư tổng bị cắt rồi tách ra khi mở tab Groups hoặc Friends; năm vật ở khung “Start your first group” bay lơ lửng, vuốt càng nhanh bay càng mạnh; icon Type nào được chọn thì icon đó chuyển động. Bật Reduce Motion thì hiện hình tĩnh. Mới xem qua video mô phỏng, chưa build bằng Xcode và chưa xem trên Simulator.
- Theo góp ý của Hoi: nhát chém pizza nhanh và mạnh hơn, hai nửa văng rộng rồi mới về chỗ; năm vật ở khung “Start your first group” trượt ngược nhau theo độ sâu khi vuốt (parallax mạnh hơn).
- Khung “Start your first group” cao hơn (260 pt) và các vật nhỏ lại, để vali và mọi vật luôn nằm trọn trong khung, kể cả khi vuốt mạnh.
- Trang case study Splitwise trên bryan-le có thêm clip ba animation, ghi rõ là video mô phỏng.
- `design/illustrations/parts.py` xuất từng lớp hình để app cho chuyển động. Bỏ `start.jpg`, thay bằng các lớp `start-*`.

### Sửa

- Tuần 2, card sorting: “Tìm khoản chi cũ” (ST-04) chuyển từ Tổng kết sang Khoản chi, “Cách chia mặc định” (SE-G4) chuyển từ Khoản chi sang Nhóm, trong Group info. Hoi đã duyệt. Nhóm có 14 thẻ, Tổng kết còn 5, Khoản chi vẫn 20. Đây là bản xếp nội bộ, chưa kiểm chứng với người dùng.
- App có giao diện bản 3, sau khi Hoi duyệt cả hình và UI: nền trắng, danh sách không có thẻ bao, tab gạch chân, ô tìm kiếm ở đầu trang, Settle up và Add expense ghim trên thanh tab, biểu đồ số dư dạng bậc trên nền chấm, Add expense có bàn phím số riêng. Tính năng và phép tính giữ nguyên.
- Thay toàn bộ hình trong app: 32 icon và 6 cảnh dựng bằng Blender, mã ở `design/illustrations`. Bỏ `draw.js`.
- App: vali chỉ khép lại sau khi đóng màn Payment recorded, nên nhìn thấy được; thông báo “Expense saved” không che khoản vừa thêm; dòng số dư ở Add expense đứng yên khi lưu xong.
- Trang case study Splitwise trên bryan-le theo giao diện bản 3: video bìa, 3 clip, ảnh màn hình, phần giao diện và design system.
- Thêm `docs/tuan-4-giao-dien-ban-3.md`, cập nhật hướng thị giác trong `CLAUDE.md`.
- Figma theo giao diện bản 3, theo yêu cầu của Hoi: design system có 48 component, 85 variables, 18 text style cho app, 32 icon và 6 cảnh, 33 icon đường; dựng lại 45 màn hình của tuần 3 và tuần 4, khung case study và 12 slide; trang “Màn hình app prototype” có 38 ảnh mới ở phần đầu. Tài liệu tuần 3, tuần 4, case study và kịch bản trình bày cập nhật theo.

## 2026-12-27

### Sửa

- Bản xem trước 3: icon và hình minh hoạ theo hai ảnh mẫu Hoi gửi. Icon khối tròn nhìn chính diện, chuyển màu bằng hạt; tranh có chất liệu thật và kính mờ. Hình ở `design/proposals/giao-dien-3/`. App chưa đổi, chờ Hoi duyệt.
- Bản xem trước 2: icon và hình minh hoạ 2.5D theo góp ý của Hoi, cùng góc isometric, ba sắc độ phẳng. Thêm tranh cho màn chưa có nhóm. Hình ở `design/proposals/giao-dien-3/`. App chưa đổi, chờ Hoi duyệt.
- Bản xem trước giao diện mới, theo yêu cầu của Hoi: icon khối 3D và tranh phẳng học từ Grab, Uber Eats; UI học từ Coinbase. 16 icon, 2 tranh, 6 màn ở `design/proposals/giao-dien-3/`. App chưa đổi, chờ Hoi duyệt.
- Thêm quy định vào `CLAUDE.md`: thay đổi giao diện phải được Hoi duyệt bản xem trước rồi mới làm vào app.
- Trang case study trên bryan-le có animation như trang peopleDesk, theo yêu cầu của Hoi: ảnh bìa là video, ảnh thu nhỏ ở trang dự án là GIF, 3 clip có con trỏ chạm và phóng to vào chỗ đang nói. Máy bật giảm chuyển động thì chỉ thấy ảnh tĩnh.
- Figma và case study theo cách Hoi đã chọn cho phần ai trả ai: hai tab “3 payments” và “6 payments” ngay trên danh sách. Dựng lại các màn Settle up, bỏ component Payment map (còn 40 component), thêm màn “Hai cách trả bằng nhau”, thay ảnh trong case study, slide và trang ảnh prototype.
- Trang case study trên bryan-le: clip, ảnh bìa và phần Thanh toán theo bản hai tab; giữ bản dải tiền làm phương án đã thử.
- Settle up: thay sơ đồ và công tắc bằng hai tab “3 payments” và “6 payments” ngay trên danh sách, theo cách H mà Hoi chọn. Mọi khoản trả nằm trong một danh sách, khoản của bạn ở trên cùng.
- Vẽ thêm 3 cách đơn giản hơn cho phần ai trả ai, theo yêu cầu của Hoi: một mũi tên, chỉ con số, đổi bằng tab. Hình ở `design/proposals/ai-tra-ai-3-cach-don-gian.png`. App chưa đổi, chờ Hoi chọn.
- Vẽ 5 phương án khác cho phần ai trả ai ở Settle up vì Hoi thấy bản dải tiền còn xấu. Hình ở `design/proposals/ai-tra-ai-5-phuong-an.png`. App chưa đổi, chờ Hoi chọn.
- Trang case study Splitwise trên bryan-le theo giao diện mới: ảnh bìa, 3 clip, ảnh màn hình, phần giao diện và design system, sơ đồ ai trả ai.
- Settle up: vẽ lại sơ đồ ai trả ai theo yêu cầu của Hoi, học từ Venmo và Origin. Người trả bên trái, người nhận bên phải, mỗi khoản trả là một dải dày theo số tiền. Chi tiết ở mục 6 của `docs/tuan-4-giao-dien-moi.md`.
- Figma và case study theo giao diện mới “Cắt ra, khép lại”, theo yêu cầu của Hoi. Design system có 41 component, 77 variables, 13 text style, 35 hình minh hoạ và 23 icon nét; dựng lại 45 màn hình của tuần 3 và tuần 4, khung case study và 12 slide. Case study có mục mới kể vì sao đổi giao diện và học từ Gojek, Coinbase, Cash App. Tài liệu tuần 3, tuần 4, kịch bản và `CLAUDE.md` cập nhật theo.
- Figma, trang “Màn hình app prototype”: thêm 31 ảnh của giao diện mới ở phần đầu, 174 ảnh cũ ghi rõ là giao diện cũ, chưa chụp lại.
- App: khi chưa có nhóm hoặc chưa có bạn bè, thẻ hướng dẫn gọn lại để nút tạo nhóm, thêm bạn không bị thanh tab che.
- App có giao diện mới, “Cắt ra, khép lại”, theo yêu cầu của Hoi: chỉ giữ logo và màu thương hiệu Splitwise. Hình của mỗi nhóm bị cắt thành số mảnh bằng số người và khép lại khi trả hết. Đổi font, khối màu, thẻ nhóm, thanh tab, nút, màn trống, màn chào, màn trả tiền; Trip line vẽ thành bậc khối có hình của từng khoản chi. Thêm 35 hình minh hoạ vẽ riêng cho app. Reference và lý do ở `docs/tuan-4-giao-dien-moi.md`; quy định về hướng thị giác trong `CLAUDE.md` cập nhật theo.
- Figma: thay 14 ảnh prototype theo bản app có hai phép tính mới, phóng to 4 màn edge case trong case study. Bảng khác biệt giữa Figma và prototype ở `docs/tuan-4-tinh-nang-va-case-study.md` cập nhật theo app hiện tại.
- Màn nhóm có phép tính ngay dưới số dư, ví dụ “You paid $114.00 − your share $209.00”; bấm vào mở Summary. Settle up và màn ghi thanh toán có thẻ “Why $95.00?”: từng khoản nợ gốc cộng ra số phải trả, mỗi dòng mở ra các khoản chi tạo nên nó. Thẻ ẩn khi tắt Fewest payments. Có thêm test với 300 nhóm ngẫu nhiên.
- Màn ghi thanh toán: câu “This only records a payment. No money moves.” nằm ngay trên nút Record, không phải cuộn xuống mới thấy.
- Trang nhóm không còn khoảng trống thừa phía trên số dư sau khi lưu khoản chi. Nguyên nhân là danh sách khoản chi ước lượng sai chiều cao.
- Tài liệu và file Figma theo quy định giữ nhận diện thương hiệu của Splitwise: sửa ràng buộc thương hiệu ở tài liệu tuần 1 đến 4, case study và slide; thay ảnh màn Welcome và About của prototype.
- Tên app trên màn hình Home đổi từ “Split Concept” về Splitwise. Màn Welcome và About vẫn ghi rõ đây là bản concept, không phải sản phẩm của Splitwise, Inc.

### Thêm

- Icon cho app: dùng icon gốc của Splitwise, theo yêu cầu của Hoi.
- Quy định mới trong `CLAUDE.md`: dự án chỉ làm mới giao diện, không đổi bộ nhận diện thương hiệu của Splitwise.

## 2026-12-26

### Sửa

- Figma: thay 19 ảnh ở trang “Màn hình app prototype” theo lần sửa mới của app. Trong design system, icon danh mục xe đổi từ xe đạp sang vô lăng cho khớp với app; thẻ nhóm mẫu ở trạng thái được nợ và nhóm mới hiện đúng số tiền và nút.
- Sửa 6 lỗi nhỏ thấy khi chụp toàn bộ màn hình: nút Done ở màn Split chỉ bấm được khi đã chia đủ tiền, bàn phím luôn sáng, danh mục Car and bike dùng icon vô lăng thay cho xe đạp, dòng “Paid…, share…” nằm trên một hàng, phần xem trước Whiteboard không bị cắt giữa chừng, dòng mô tả khi xoá bạn khớp với cách app hoạt động.
- Figma: chuyển nội dung tuần 2 và tuần 3 vào trang của tuần 1, mỗi tuần một section, theo yêu cầu của Hoi. Quy định đã ghi vào `CLAUDE.md`.
- Figma: đổi design system, màn hình và tài liệu tuần 3 sang font Plus Jakarta Sans, icon một màu và bảng màu lấy từ app Splitwise gốc. Chữ trên nút cam tăng lên 19 pt Bold để đủ tương phản. `docs/tuan-3-design-system.md` cập nhật theo.
- Đổi toàn bộ màu của prototype sang màu thương hiệu của app Splitwise gốc, theo yêu cầu của Hoi: xanh lá, cam cho Settle up, chữ màu than, tím cho gói Pro. Màu lấy từ các màn Splitwise trên Mobbin. Font, bố cục và quy định icon một màu giữ nguyên. Bảng màu nằm trong `docs/tuan-3-font-va-mau.md`, mục 3.
- Tên khoản chi trong danh sách không còn bị cắt khi vẫn đủ chỗ, ví dụ “November rent”.
- Thiết kế lại thẻ nhóm ở màn Groups và đưa mọi icon về một màu, theo yêu cầu của Hoi: icon đặc xanh dương trên ô xanh nhạt cho nhóm, 14 danh mục và thanh toán; biểu đồ danh mục cũng một màu. Thẻ nhóm có thêm nút đi thẳng tới việc cần làm. Reference nằm trong `docs/tuan-3-the-nhom-va-icon.md`. Quy định về màu icon đã ghi vào `CLAUDE.md`.
- Đổi font của prototype sang Plus Jakarta Sans và bảng màu sang xanh dương, navy và vàng, theo yêu cầu của Hoi. Bố cục và Trip line giữ nguyên. Reference, token và lý do nằm trong `docs/tuan-3-font-va-mau.md`.
- Sửa giao diện các màn chính sau khi học từ 8 app trên 4,4 sao trên Mobbin, vẫn theo Look B, Trip line: số dư sau từng khoản chi, việc cần làm trên thẻ nhóm, bốn nút tắt ở màn nhóm, phần tiền của từng người khi thêm khoản chi, nút “Full” và “Half” khi trả tiền, màn “Payment recorded”, biểu đồ danh mục dạng thanh, Activity chia theo thời gian. Reference và lý do nằm trong `docs/tuan-3-hoc-giao-dien.md`.
- Sửa sau khi bấm thử các flow còn lại trên iOS Simulator: báo rõ khi thêm lại người đã chặn, bỏ cách chia theo phần trăm khi xoá một thành viên trong đó, lỗi khi lưu khoản chi không còn nằm khuất dưới bàn phím, tổng nợ hiện loại tiền lớn nhất khi đổi tiền mặc định, ô tiền Yên và Đồng gợi ý số không có phần lẻ.
- Sửa sau khi bấm thử 3 flow chính trên iOS Simulator (iPhone 17, iOS 26.5): VoiceOver chỉ đọc màn đang mở, nút hiện mật khẩu có nhãn đúng, số tiền ở màn thanh toán nằm giữa, chữ “Logging in…” không đè lên nút, các hàng chưa đọc trong Activity liền nhau.
- Sửa lỗi build và lỗi giao diện sau khi xem 36 màn hình: thanh trạng thái đọc được trên cả nền sáng và nền tối, tiêu đề mục không còn nằm đè lên khối xanh ở màn bạn bè, bỏ thẻ trống ở màn nhắc nợ, bỏ dấu trừ trước $0.00 ở màn tổng kết, danh sách cuộn hết tới cạnh dưới.

### Thêm

- Figma: trang “Màn hình app prototype” có 174 màn hình chụp từ app SwiftUI trên iOS Simulator, chia theo 9 flow, theo yêu cầu của Hoi. Đây là ảnh, không phải layer sửa được.
- Tuần 4: UI cho Thêm khoản chi (13 màn) và Thanh toán (16 màn), 14 component mới, case study, 12 slide và kịch bản trình bày 15 phút. Tài liệu: `docs/tuan-4-tinh-nang-va-case-study.md`, `docs/tuan-4-case-study.md`, `docs/tuan-4-kich-ban-trinh-bay.md`. Chưa tập, chưa mock interview và chưa có mentor review.
- Ảnh chân dung thật cho mọi người dùng mẫu, thay cho chữ viết tắt. Ảnh từ Unsplash; nguồn từng ảnh nằm trong `ios/SplitConcept/Photos/CREDITS.md`. Người mới thêm vào app vẫn hiện chữ viết tắt.
- Quy định mới trong `CLAUDE.md`: chỉ mở app trên iOS Simulator.
- App SwiftUI trong `ios/` dựng lại theo Look B, Trip line, với các flow của Splitwise iOS trên Mobbin. Đăng nhập, thanh toán, kết nối ngân hàng và gói Pro là mô phỏng với dữ liệu mẫu.
- Tài liệu `docs/tuan-3-prototype-flow.md` đối chiếu 62 flow trên Mobbin với chỗ mở trong prototype. 3 flow trong số 65 chưa tìm được tên.
- Phần tính tiền hỗ trợ 5 cách chia, nhiều người cùng trả, nhiều loại tiền và một lần thanh toán cho nhiều nhóm.
- Font Bricolage Grotesque đi kèm app, theo giấy phép SIL OFL.
- Lệnh `ios/MacPreview/build.sh --snapshots <thư mục>` lưu ảnh các màn hình để kiểm tra giao diện.

## 2026-12-25

### Sửa

- Hoi chọn Look B, Trip line. Tài liệu Tuần 2 và Figma đã ghi quyết định này; font của sản phẩm đổi từ Archivo sang Bricolage Grotesque.
- Làm lại card sorting, IA và user flow của Tuần 2 theo format mẫu của Hoi: 68 thẻ có mã (CS-02), nhóm dự kiến (CS-04), IA mỗi module một tông màu (CS-05) và 3 flow dạng swimlane. Dữ liệu sơ đồ nằm trong `docs/tuan-2-so-do.json`.
- Audit lại Splitwise trên đủ 65 flow, 170 màn của trang Mobbin (bản đầu mới xem 53 flow). Thêm vấn đề UX-08 đến UX-11, sửa thứ tự ưu tiên và 15 dòng trong function list.
- Thêm frame ảnh bằng chứng cho từng vấn đề trong file Figma SplitWise.

### Thêm

- Tài liệu Tuần 3 `docs/tuan-3-design-system.md`: DoD, đối chiếu Ant Design v6, design system theo Look B, đánh giá wireframe AI và tính năng “Kiểm tra số dư và sửa khoản sai”. Trang “Tuần 3” trong file Figma SplitWise có 83 variables, 23 component, wireframe và 16 màn hình. Chưa có review của mentor và chưa thử với người dùng.
- Wireframe HTML cho 3 flow trong `docs/tuan-3/`: `wireframe-v1.html` là bản AI tạo, `wireframe-v2.html` là bản đã đánh giá và chỉnh.
- Tài liệu Tuần 2 `docs/tuan-2-define-look-feel.md`: IA và sitemap đề xuất, bộ 36 thẻ card sorting, audit 7 đối thủ trên 4 sao, benchmarking, 6 insight, 3 user flow, moodboard và 2 Look. Card sorting với người thật và việc stakeholder chọn Look chưa làm. Cùng nội dung nằm ở trang “Tuần 2” trong file Figma SplitWise, thêm sitemap, sơ đồ flow, bộ thẻ, ảnh đối thủ, moodboard và 2 Look chỉnh sửa được.
- File `CLAUDE.md` ghi các quy định làm việc của dự án.
- Tài liệu Tuần 1 `docs/tuan-1-brief-function-list.md`: brief, function list và UX audit cho dự án redesign, dựa trên 65 flow Splitwise iOS trên Mobbin. Cùng nội dung được đặt trong file Figma SplitWise, gồm 5 frame “Tuần 1”.
- Bản xem thử trên Mac trong `ios/MacPreview`: chạy app SwiftUI trong khung iPhone 393 × 852 pt, build bằng `ios/MacPreview/build.sh`, không cần Xcode.
- File `CHANGELOG.md` để ghi lại mọi thay đổi của dự án.
- App SwiftUI trong `ios/` với ba màn hình: chuyến đi, thanh toán và thêm khoản chi. App dùng dữ liệu mẫu, không có backend.
- Swift package `ios/TripLedger` chứa phần tính tiền, chuyển từ `prototype/engine.js`, kèm test.
- Case study tiếng Việt và tiếng Anh, prototype web bấm được và test cho phần tính tiền.
