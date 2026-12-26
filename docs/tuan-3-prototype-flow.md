# Tuần 3: flow Splitwise trong prototype SwiftUI

Bảng này đối chiếu các flow Splitwise iOS trên Mobbin với prototype trong `ios/`. Mobbin quyết định phạm vi và các bước, còn giao diện theo Look B, Trip line. Tra ngày 2026-12-26.

Trang Splitwise trên Mobbin có 65 flow (số đếm ở Tuần 1). Tìm được tên 62 flow và cả 62 đều có trong prototype. 3 flow còn lại không hiện trong kết quả tìm kiếm: **Cần kiểm chứng**.

“Mô phỏng” nghĩa là màn hình bấm được nhưng không có máy chủ, tiền hay tài khoản thật phía sau.

## Đăng nhập

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| Onboarding | Mở app khi đã đăng xuất, chọn Create account | Mô phỏng |
| [Logging in](https://mobbin.com/flows/e2a569dd-fab0-4e7f-ab05-fa0dd4b438b3) | Log in | Mô phỏng |
| [Resetting password](https://mobbin.com/flows/d3436729-38d5-41cc-9ab6-a29896419508) | Log in, Forgot your password? | Mô phỏng, không gửi email |
| [Changing a country](https://mobbin.com/flows/9004b538-d17f-4ca3-9a84-538aede75092) | Create account hoặc Account, Profile |  |
| [Changing a currency](https://mobbin.com/flows/d8953d71-1542-46ac-93aa-c226edd7cb6e) | Create account hoặc Account, Profile |  |

## Khoản chi

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Adding an expense](https://mobbin.com/flows/e9dc26d9-69a7-46e6-8219-5ed215561895) | Nút + ở thanh dưới |  |
| [Adding an expense (group)](https://mobbin.com/flows/d4124c7f-552c-4957-8b94-8ed0fd2d853c) | Trong nhóm, Add expense |  |
| [Adding a group](https://mobbin.com/flows/cd4bb808-10bd-4ce6-b0d7-87dd2c6c0e0e) | Add expense, Group |  |
| [Adding a note](https://mobbin.com/flows/f81af914-b22e-44a1-a1fc-8918505516f0) | Add expense, Notes |  |
| [Editing expense detail](https://mobbin.com/flows/39140231-6193-4d2c-bd38-ad1f3f4adaa5) | Add expense với một người, Split | 4 lựa chọn nhanh |
| [Editing split options](https://mobbin.com/flows/c539ec1a-b25e-46d0-bfad-4fbb01d514c2) | Add expense, Split | Đủ 5 cách chia |
| [Changing payer](https://mobbin.com/flows/652a4440-9c34-44fc-9cd4-fcbdcabf86cb) | Add expense, Paid by | Có nhiều người cùng trả |
| [Changing a category](https://mobbin.com/flows/4a78a394-4418-47e8-9974-cfdbdbf93209) | Add expense, icon loại |  |
| [Importing a receipt](https://mobbin.com/flows/973eb780-6f72-4489-8bf5-da466a4c4bf3) | Add expense, Receipt | Mô phỏng, một hóa đơn mẫu |
| [Editing a receipt detail](https://mobbin.com/flows/32960404-ae98-480b-bbd8-ac3792e4ae7c) | Scan and split by item | Mô phỏng |
| [Adding an item](https://mobbin.com/flows/2d19b1bf-55fb-4ee5-b1e1-009a1b464304) | Check the items, Add item |  |
| [Adding an adjustment](https://mobbin.com/flows/233d4a6d-72fc-46fe-86d8-8cd795330352) | Tax, tip and discount, Add a line |  |
| [Expense detail](https://mobbin.com/flows/708c399d-8d25-431a-a0ba-8ea92b240b47) | Bấm vào một khoản |  |
| [Commenting an expense](https://mobbin.com/flows/6c76d94f-c362-4000-a716-0a389d9b099e) | Cuối màn khoản chi |  |
| [Expense detail (deleted)](https://mobbin.com/flows/56eaa8a7-588e-4ba5-a6dc-6d153d92eed1) | Activity, Sam deleted “Brunch” |  |
| [Restoring an expense](https://mobbin.com/flows/bfa37c3e-254e-4632-a452-f5803495a8ad) | Khoản đã xóa, Restore |  |

## Thanh toán

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Recording a payment](https://mobbin.com/flows/b4fc54bb-498a-4a9f-803c-dbd6f270ffaf) | Settle up | Chỉ ghi lại, không chuyển tiền |
| [Sending a reminder](https://mobbin.com/flows/6f958fce-0887-41ec-828a-cedad0f2235a) | Bạn đang nợ mình, Remind | Mô phỏng. Chỉ hiện khi họ nợ mình |
| [Group balances](https://mobbin.com/flows/d12d2ff4-5576-4a34-ae8c-9ace8b28ecac) | Trong nhóm, Balances |  |
| [Turning on simplify debts](https://mobbin.com/flows/8a55dc03-edd3-4b0c-88a2-00372f66ed5d) | Balances hoặc Settle up, Fewest payments |  |

## Nhóm

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Groups](https://mobbin.com/flows/0118cff2-cee0-4b3e-ba2a-ec675ef38f4c) | Tab Groups |  |
| [Group detail](https://mobbin.com/flows/61b649dd-8997-40ff-bff5-4db8e0142180) | Bấm vào một nhóm |  |
| [Creating a group](https://mobbin.com/flows/48011a8d-9b9a-4a35-870f-95460cfd3795) | Create group | Chưa có ảnh nhóm |
| [Enabling settle up reminders](https://mobbin.com/flows/74e34400-3c97-4ae2-b18e-fb2f33ef3306) | Create group, Home | Lưu lịch, chưa gửi thông báo |
| [Enabling balance alert](https://mobbin.com/flows/8cfd9ff4-5146-49bd-8309-f58e0d2a328d) | Create group, Couple | Lưu mức, chưa gửi thông báo |
| [Adding a member](https://mobbin.com/flows/9b15f463-36ad-4752-9ccc-aec98127fa83) | Group info, Add people |  |
| [Group settings](https://mobbin.com/flows/d3eee4c6-bb60-4903-a7be-8597be5b4c95) | Group info |  |
| Enabling default split | Group info, Default split |  |
| [Editing a whiteboard](https://mobbin.com/flows/eccfbab1-7ef8-4026-bf29-57261935e191) | Trong nhóm, Whiteboard |  |
| [Totals](https://mobbin.com/flows/b707e031-3411-4031-83f9-bcd7ab239efd) | Trong nhóm, Summary |  |
| [Charts information](https://mobbin.com/flows/975e9ac6-38b2-4157-9aac-a45153ec4d63) | Summary, What these words mean |  |
| [Charts](https://mobbin.com/flows/47807445-8102-4c8c-b622-5057d6925c95) | Summary, Charts |  |
| [Chart view](https://mobbin.com/flows/4a5f2fca-1e16-4cef-ac12-f2593b26d849) | Charts, By category và Over time |  |

## Bạn bè

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Friends](https://mobbin.com/flows/1a29c121-9292-4933-b14f-dd64aecfcf00) | Tab Friends |  |
| [Filtering friends](https://mobbin.com/flows/d9c305ba-e6f6-4cc6-b3ec-dab5f5989ab8) | Hàng chip lọc |  |
| [Adding a friend](https://mobbin.com/flows/bf5fa9c0-1639-4c23-8f3d-cabcd681ca04) | Add friend | Không gửi lời mời thật |
| [Friend profile](https://mobbin.com/flows/8d86dba8-fbbc-486e-8187-e45c6d882b18) | Bấm vào một người |  |
| [Friend settings](https://mobbin.com/flows/b9ede8e9-031a-4b08-bb63-d8d1a731c109) | Icon bánh răng |  |
| [Removing a friend](https://mobbin.com/flows/52b3337d-871c-46c5-a9a5-bcb3991efa0c) | Friend settings hoặc Group info | Flow này trên Mobbin là gỡ người khỏi nhóm; prototype có cả hai |
| [Blocking a user](https://mobbin.com/flows/5b0ff69d-a53c-4f63-b862-c467983f4701) | Friend settings, Block |  |
| [Scanning a code](https://mobbin.com/flows/ffe0994e-10c9-4489-8b5d-23c1ea30ea5a) | Account, Scan or show code | Không mở camera |
| [My code](https://mobbin.com/flows/6c710239-89fa-493d-98f3-9888c4901bb9) | Scan or show code, My code |  |

## Hoạt động và tìm kiếm

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Activity](https://mobbin.com/flows/0d4a31a9-47ea-4e71-9c50-8232921e5894) | Tab Activity |  |
| [Connect to an account](https://mobbin.com/flows/053bc073-3ad3-47e3-b9eb-48342d3347d9) | Activity, Connect an account | Mô phỏng, ngân hàng không có thật |
| [Searching Splitwise](https://mobbin.com/flows/b649cb4a-0d38-48d5-99d8-9bc6d634f20c) | Icon kính lúp |  |

## Tài khoản

| Flow trên Mobbin | Mở trong prototype | Ghi chú |
|---|---|---|
| [Account](https://mobbin.com/flows/3c55f65a-7b55-4b26-820e-1fd1d13f4f0f) | Tab Account |  |
| [Account settings](https://mobbin.com/flows/b65cd9e6-5d92-412e-b897-0a59f06b0b6b) | Account, thẻ hồ sơ | Chưa đổi được ảnh đại diện |
| Changing password | Security, Change password |  |
| [Customizing notifications](https://mobbin.com/flows/95eab910-eebc-4880-8c6a-3f122be8a91c) | Account, Notifications | Tự lưu |
| Enabling Face ID | Account, Security | Mô phỏng |
| Connected accounts | Account, Connected accounts |  |
| [Manage blocklist](https://mobbin.com/flows/7633d622-44ec-4d78-8401-a2292f722a72) | Account, Blocked people |  |
| [Subscribing to Splitwise Pro](https://mobbin.com/flows/e87bd50c-e9be-4f65-ba5c-8878345a7895) | Account, See Pro | Mô phỏng, giá là ví dụ |
| Benefits | Màn Pro và Your plan |  |
| Subscription detail | Account, Manage plan |  |
| Logging out | Account, Log out |  |
| [Deactivating account](https://mobbin.com/flows/8451202a-9603-469c-9812-678f1f41b5ed) | Profile, Close your account | Mô phỏng |

## Khác Splitwise có chủ ý

- Nút thêm khoản chi nằm trong thanh dưới, không nổi che danh sách (UX-05).
- Một lần thanh toán gộp được nợ trong nhóm và ngoài nhóm (UX-08).
- Màn chặn nói rõ nhóm nào bị ẩn và số dư còn lại (UX-09).
- Chỉ nhắc nợ khi người kia đang nợ mình (UX-10).
- Tiền tệ được gợi ý theo quốc gia (UX-11).
- Tìm kiếm và thêm khoản chi không giới hạn ở bản miễn phí của prototype.
