# ILSUNG-TECH – Production Manpower & OT Management

## Nội dung
- `index.html`: ứng dụng web chạy tĩnh, tương thích GitHub Pages.
- `supabase.sql`: schema, trigger và RLS để nhiều tài khoản dùng chung dữ liệu.
- `assets/sample_prod_p_standards.json`: dữ liệu minh họa trích từ sheet `W51 T5,6,7` trong workbook được cung cấp.
- `assets/Standard_Reference.xlsx`: workbook gốc tham chiếu.
- `assets/OT_Reference.webp`: ảnh OT mẫu ngày 12/12/2026.

## Chạy thử ngay
1. Giải nén ZIP.
2. Mở `index.html` bằng Chrome/Edge.
3. Chọn **Vào chế độ Demo**.
4. Trong Demo, dữ liệu lưu trên `localStorage` của trình duyệt đang dùng. Đây là chế độ thử giao diện/chức năng; chưa đồng bộ giữa nhiều máy.

## Triển khai GitHub Pages
1. Tạo GitHub repository, ví dụ `ilsung-manpower-ot`.
2. Upload toàn bộ nội dung thư mục này lên root của repository (đảm bảo `index.html` nằm ở root).
3. Vào **Settings → Pages**.
4. Chọn **Deploy from a branch**, branch `main`, folder `/ (root)`, Save.
5. Mở URL GitHub Pages được GitHub cấp.

Không cần build vì đây là static web app. Thư viện XLSX và Supabase JS được tải từ CDN, vì vậy trình duyệt cần Internet.

## Bật dữ liệu dùng chung nhiều người (Supabase)
1. Tạo Supabase project.
2. Mở **SQL Editor**, chạy toàn bộ `supabase.sql`.
3. Trong **Authentication → Users**, tạo tài khoản Admin đầu tiên và các tài khoản User.
4. Chạy SQL thay email bên dưới bằng email Admin:
   ```sql
   update public.profiles
   set role='admin', approved=true
   where email='admin@company.com';
   ```
5. Đăng nhập chế độ Demo → Settings, nhập Supabase Project URL và anon/publishable key rồi Save. Đăng xuất.
6. Đăng nhập bằng tài khoản Supabase. Admin tạo người dùng trong Authentication → Users. Profile mới mặc định `approved=false`, `role=user`.
7. Admin duyệt User và gán Line bằng SQL:
   ```sql
   update public.profiles
   set approved=true, role='user'
   where email='leader@company.com';

   insert into public.user_line_access(user_id,line_name)
   select id,'LINE 01' from public.profiles
   where email='leader@company.com';
   ```
   Lặp `insert` cho từng Line được giao. Người dùng chỉ được đọc/ghi Actual cho Line đã gán. Admin xem toàn bộ.
8. Mỗi trình duyệt/máy cần nhập Project URL + anon key một lần ở Settings. Chỉ dùng anon/publishable key; **tuyệt đối không đưa service_role key vào frontend**.

## Quy tắc dữ liệu
- Manpower Standard: Admin upload Excel theo tuần. Ứng dụng lọc chính xác `Part = PROD P`, bỏ các bộ phận khác; bỏ dòng Total tổng hợp; đọc Working Position, System Group, Type of Manpower và ưu tiên cột Y (`Total / Standard MP`) trong cấu trúc workbook mẫu. Admin xem trước và xác nhận trước khi lưu.
- Actual: User nhập theo ngày, ca và Line được phân quyền.
- GAP: `Actual - Standard`. Dashboard tổng Actual trong tuần để tham khảo; khi so sánh GAP cần cùng kỳ/ngày chốt vì Standard là chuẩn tuần còn Actual là dữ liệu theo ngày. Báo cáo chi tiết lưu từng ngày.
- OT: Admin tải ảnh làm chứng từ, sau đó nhập số lượng người vào sáu nhóm giờ đang thể hiện trên mẫu: HC 1H, HC 3H, Ca ngày 3H, Ca ngày 3.5H, nhóm 3H, nhóm 3.5H. Tổng giờ = tổng (số người × giờ). Ảnh mẫu có cột nhóm OT bên phải chưa thể hiện nhãn nhóm rõ ràng, nên trong giao diện giữ tên trung tính “Nhóm OT” để Admin xác nhận.
- Export: XLSX gồm sheet Manpower_OT, Actual_Detail và OT_Detail.

## Giới hạn bản thử nghiệm hiện tại
- Chế độ Demo lưu dữ liệu cục bộ trên một trình duyệt, không phải database dùng chung.
- Bản hiện tại chưa tự OCR/đọc số liệu từ ảnh OT. Admin đối chiếu ảnh và nhập số lượng; việc này tránh nhận diện sai khi ảnh có dấu gạch, ô trống hoặc nhiều cột.
- Trong cấu hình Supabase, tạo tài khoản và phân quyền User/Line thực hiện tại Supabase Auth + SQL theo hướng dẫn trên. Giao diện quản trị người dùng hiện là màn hình hướng dẫn/ghi nhận phân quyền Demo.
- Ảnh gốc trong Demo chỉ được chọn làm chứng từ trong thao tác hiện tại; chưa upload binary ảnh lên Supabase Storage.
- Dashboard GAP là phép trừ giữa tổng Actual đã nhập trong tuần và Standard tuần; để quản trị chính xác theo ngày, hãy xem báo cáo chi tiết/ngày. Không cộng các bản ghi nhiều ngày để gọi là số nhân lực hiện diện đồng thời.

## Dữ liệu tham chiếu Excel
Workbook có nhiều sheet lịch sử. Mẫu JSON chỉ là bản tham chiếu từ sheet `W51 T5,6,7`; khi Admin upload file tuần mới, ứng dụng sẽ đọc sheet có `PROD P` và tạo tiêu chuẩn tuần mới.


## Cấu hình Supabase dùng chung cho tất cả máy (bản cập nhật)

1. Mở file `config.js` trong thư mục gốc bằng Notepad hoặc VS Code.
2. Thay `PASTE_SUPABASE_PROJECT_URL_HERE` bằng Project URL trong Supabase → Project Settings → API.
3. Thay `PASTE_SUPABASE_ANON_OR_PUBLISHABLE_KEY_HERE` bằng anon/public key (hoặc publishable key) của dự án.
4. Lưu file và upload/commit `config.js` cùng `index.html` lên GitHub Repository (ghi đè file cũ).
5. Sau khi GitHub Pages cập nhật, tất cả máy truy cập website sẽ tự lấy cấu hình từ file này; không cần nhập URL/key trên từng máy.

Lưu ý bảo mật: anon/publishable key được thiết kế để sử dụng ở frontend; an toàn phụ thuộc vào RLS và quyền truy cập đã cấu hình. Không bao giờ đưa `service_role` hoặc secret key vào `config.js` hay bất kỳ file frontend nào.
