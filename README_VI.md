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
