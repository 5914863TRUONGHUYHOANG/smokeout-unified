# Smoke Out (Unified Frontend + Backend)

Dự án hợp nhất **Smoke Out** gồm:
- `backend/` — Node.js (Express) + PostgreSQL + AI Exercise Recommendation (`운동추천`)
- `frontend/` — Flutter App (Web / Mobile / Desktop) đã kết nối đầy đủ mọi màn hình với Backend API

## 1. Khởi chạy Database & Backend

```bash
cd backend
docker compose up -d
npm install
npm run dev
```

Backend mặc định chạy tại `http://localhost:3000` (PostgreSQL trên cổng `5433`).
Tài khoản test có sẵn: `test@gmail.com` / `123456` (có thể tạo lại bằng `node --env-file=.env test_db.js`).

## 2. Khởi chạy Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

> Lưu ý: Nếu chạy trên Android Emulator, thay `API_BASE_URL` thành `http://10.0.2.2:3000`.

## 3. Các tính năng đã liên kết Frontend ↔ Backend

| Màn hình Frontend | API Backend | Chức năng |
|---|---|---|
| **Login / Signup** (`login.dart`) | `POST /api/auth/login`, `POST /api/auth/signup` | Đăng nhập, đăng ký tài khoản mới, lưu phiên `x-user-id` |
| **Home** (`home.dart`, `home_smoke_sataus.dart`) | `GET /api/me/summary`, `POST /api/points/claim-milestones`, `POST /api/smoke-logs` | Hiển thị số ngày cai thuốc, số điếu đã tránh, tiền tiết kiệm, hạng, bước chân/calo hôm nay, nhận thưởng mốc ngày, ghi nhận hút thuốc |
| **운동추천 (Workout Reco)** (`exercise.dart`, `exercise_dialog.dart`, `exercise_detail.dart`) | `POST /api/recommendations`, `GET /api/exercises`, `POST /api/exercise-logs`, `POST /api/health/records` | Gợi ý bài tập AI theo triệu chứng, mức thèm thuốc (0–10), thời gian, địa điểm, dụng cụ, thể lực & lưu ý sức khỏe; hiển thị bài tập ưu tiên + 3 bài thay thế; ghi nhận hoàn thành bài tập + mức thèm sau tập + tự động xác thực & cộng điểm |
| **Ranking** (`ranking.dart`) | `GET /api/rankings?period=weekly\|total`, `POST /api/points/claim-milestones` | Bảng xếp hạng tuần / tổng, podium Top 3, highlight vị trí bản thân, nhận thưởng điểm |
| **MY & Profile** (`my.dart`) | `GET /api/me/summary`, `PUT /api/profile` | Thống kê cá nhân, cập nhật nickname, email, số điếu/ngày, giá gói thuốc, mức thể lực & lưu ý sức khỏe (liên kết trực tiếp bộ lọc an toàn của `운동추천`) |
| **Settings** (`setting.dart`) | `GET/PUT /api/settings/notifications`, `POST /api/points/claim-milestones` | Đồng bộ 3 công tắc thông báo, xem/nhận điểm, mở sửa hồ sơ, đăng xuất |
