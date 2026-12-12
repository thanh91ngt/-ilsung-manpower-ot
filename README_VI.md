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
