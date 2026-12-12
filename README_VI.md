# ILSUNG-TECH – Production Manpower & OT Management V1.3

## Cập nhật V1.3
- Hiển thị rõ Standard MP – Ca đêm trên Dashboard, Actual Manpower và Manpower Standard.
- Trang Manpower Standard có KPI tổng Standard ca đêm, Direct, Indirect và số vị trí.
- Bảng tiêu chuẩn hiển thị đủ Part, Working Position, Standard (mô tả nhóm/Line), Type of Manpower và Standard MP – Ca đêm.
- Có ô tìm kiếm Position / Standard / Type để dễ theo dõi.
- Import vẫn lọc Part = PROD P và lấy Standard MP ở cột Ca đêm (cột S trong file Excel mẫu).

## Cập nhật GitHub Pages
1. Giải nén ZIP.
2. Upload các file trong thư mục vào Repository, ghi đè file cũ.
3. Giữ nguyên `config.js` hiện tại của bạn (nếu đã cấu hình Supabase URL và anon/publishable key).
4. Commit changes, chờ GitHub Pages triển khai.
5. Mở website và nhấn Ctrl+F5.
6. Admin vào Manpower Standard, upload lại Excel tuần áp dụng nếu cần thay thế dữ liệu cũ.

Không đưa service_role hoặc Secret Key vào GitHub.


### Cập nhật V1.4 – Code từ cột J
- Trường Code hiển thị trên App được lấy từ cột J của Excel.
- Type of Manpower ở cột L vẫn được đọc nội bộ để phân loại Direct/Indirect trong KPI; không dùng làm trường Code hiển thị.
- Standard MP Ca đêm tiếp tục lấy từ cột S.


## V1.5 – Sửa đúng cấu trúc nhiều Sheet Excel
- Code lấy từ cột J (không hiển thị Type of Manpower trong bảng xem trước).
- Standard MP Ca đêm được tìm theo tiêu đề nhóm "Ca đêm" và tiêu đề con "Standard MP", không cố định ở cột S. Điều này xử lý được các Sheet có bố cục cột khác nhau (ví dụ W37 và W51).
- Khi xem trước, ứng dụng hiển thị rõ cột Excel đang dùng cho Standard MP Ca đêm.
- Khi cập nhật GitHub Pages, phải ghi đè `index.html` ở thư mục gốc Repository; không upload thư mục bọc bên ngoài. Giữ nguyên `config.js`.

## V1.6 – OCR ảnh OT và xác nhận trước khi lưu
- Admin chọn ngày OT và upload ảnh bảng OT.
- Trình duyệt dùng Tesseract.js để phóng to/tăng tương phản và nhận diện nội dung ảnh; ảnh không được gửi lên dịch vụ OCR bên ngoài.
- Chỉ giữ các dòng có Bộ phận = PROD; bỏ các dòng Total và các bộ phận khác.
- Bảng kiểm tra cho phép Admin sửa tên Line và số lượng trước khi lưu.
- Ca ngày đọc hai cột 3H và 3,5H trong vùng đỏ; Ca đêm đọc hai cột 3H và 3,5H trong vùng xanh.
- Giờ OT ca ngày = (người ngày 3H × 3) + (người ngày 3,5H × 3,5).
- Giờ OT ca đêm = (người đêm 3H × 3) + (người đêm 3,5H × 3,5).
- Hiển thị tổng nhân lực từng ca, tổng giờ từng ca và tổng giờ OT. Các cột Total đọc từ ảnh được giữ để Admin đối chiếu.
- Chỉ khi Admin bấm “Xác nhận lưu dữ liệu OT” mới ghi các dòng vào Supabase.

### Lưu ý OCR
- OCR cần kết nối Internet lần đầu để tải thư viện Tesseract.js và mô hình ngôn ngữ; quá trình nhận diện chạy trong trình duyệt.
- Ảnh cần chụp thẳng, đủ sáng, độ phân giải cao, không cắt mất cột Bộ phận / Nhóm / các cột giờ.
- OCR có thể đọc nhầm chữ số hoặc tên Line; Admin bắt buộc kiểm tra và sửa bảng xem trước trước khi xác nhận.
- Phiên bản này không lưu ảnh gốc vào Supabase Storage; chỉ lưu dữ liệu OT đã được Admin xác nhận.

### Cập nhật GitHub Pages
1. Giải nén ZIP.
2. Upload các file trong thư mục vào Repository, ghi đè `index.html` và các file ứng dụng khác.
3. **Giữ nguyên `config.js` hiện tại** để không mất cấu hình Supabase URL và public/anon key.
4. Commit changes, chờ GitHub Pages triển khai, sau đó nhấn Ctrl+F5.


## V1.7 – OT OCR review workflow fix

- OT table structure is treated as fixed; daily values may change.
- Selecting an OT image automatically starts OCR and scrolls to the review section.
- The review table shows day 3H, day 3.5H, calculated day headcount, day Total read from image, day OT hours; and the equivalent night fields.
- OCR column centers are calibrated to the fixed template: day 3H, day 3.5H, day Total, night 3H, night 3.5H, night Total.
- The UI flags a mismatch when 3H + 3.5H does not equal the Total read from the image. Admin can correct values before confirming.
- The review table is editable; changing a count updates headcount and OT-hour calculations without losing input focus.
- Supabase schema is unchanged. Keep the existing config.js when deploying.

OCR is still a best-effort browser OCR process. Always compare the detected values with the uploaded image before saving.


## V1.8 – Thêm Line và nhập tiêu chuẩn OT thủ công

- Trong bảng kiểm tra OCR có khối **Thêm Line bị OCR bỏ sót / thêm tiêu chuẩn thủ công**.
- Admin nhập tên Line và số người cho 4 nhóm: Ca ngày 3H, Ca ngày 3,5H, Ca đêm 3H, Ca đêm 3,5H.
- Nhấn **Thêm Line vào bảng kiểm tra** để thêm dòng vào danh sách chờ xác nhận.
- Các dòng OCR vẫn sửa được tên Line và cả 4 số lượng; có thể xóa dòng nhận diện sai.
- Tổng người và giờ OT được tính lại tự động. Dữ liệu chỉ ghi vào Supabase sau khi nhấn **Xác nhận lưu dữ liệu OT**.
- Nếu OCR lỗi hoặc không nhận diện được dòng nào, khu vực thêm Line thủ công vẫn hiển thị để Admin nhập dữ liệu theo ảnh.
- Giữ nguyên `config.js` khi cập nhật GitHub Pages. Không cần chạy lại SQL.


## Quy trình OT mới (V2.0)

- Admin upload ảnh bảng OT để OCR và xác nhận **TIÊU CHUẨN OT** theo ngày, Line và 4 nhóm giờ: Ca ngày 3H, Ca ngày 3,5H, Ca đêm 3H, Ca đêm 3,5H.
- Admin có thể sửa kết quả OCR, thêm Line thiếu hoặc xóa Line sai. Admin không nhập số người OT thực tế trong bước này.
- User chỉ thấy các Line đã được Admin phân quyền và tiêu chuẩn OT của ngày tương ứng. User nhập số người OT thực tế vào 4 ô nhóm giờ rồi lưu.
- Dữ liệu tách riêng: `ot_standard` (Admin) và `ot_actual` (User).

### Cập nhật Supabase bắt buộc cho V2.0
Trong Supabase SQL Editor, chạy file `supabase_ot_workflow_migration.sql` đi kèm. Migration mở rộng loại record và RLS:
- Admin được tạo/sửa/xóa `ot_standard`.
- User đã duyệt chỉ được tạo/sửa/xóa `ot_actual` cho Line được phân quyền.
- User chỉ đọc tiêu chuẩn OT của Line được phân quyền.
Không tắt RLS. Không dùng service_role ở trình duyệt.


## V2.1 – Sửa User không thấy tiêu chuẩn OT

- Tài khoản User tự chọn ngày OT có tiêu chuẩn đã được Admin công bố (mặc định là ngày mới nhất có tiêu chuẩn trên Line được phân quyền).
- Chuẩn hóa tên Line có số 0 ở đầu: `LINE 03` và `LINE 3` được xem là cùng Line khi kiểm tra quyền truy cập.
- Sau khi cập nhật GitHub, chạy thêm `supabase_ot_line_access_fix.sql` trong Supabase SQL Editor để đồng bộ kiểm tra quyền RLS.
- Nếu vẫn không hiện tiêu chuẩn, kiểm tra Admin đã xác nhận lưu đúng ngày và User đã được phân quyền đúng Line.
