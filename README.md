# Smoke Out (Unified Frontend + Backend)

통합 프로젝트 **Smoke Out** 구성:

* `backend/` — Node.js (Express) + PostgreSQL + AI Exercise Recommendation (`운동추천`)
* `frontend/` — 모든 화면이 Backend API와 완벽하게 연결된 Flutter App (Web / Mobile / Desktop)

## 1. Database & Backend 실행

```bash
cd backend
docker compose up -d
npm install
npm run dev

```

Backend는 기본적으로 `http://localhost:3000`에서 실행됩니다 (PostgreSQL 포트 `5433`).
기본 테스트 계정: `test@gmail.com` / `123456` (`node --env-file=.env test_db.js`로 재생성 가능).

## 2. Frontend (Flutter) 실행

```bash
cd frontend
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000

```

> 참고: Android Emulator에서 실행할 경우, `API_BASE_URL`을 `[http://10.0.2.2:3000](http://10.0.2.2:3000)`으로 변경하세요.

## 3. Frontend ↔ Backend 연동 기능

| Frontend 화면 | Backend API | 기능 |
| --- | --- | --- |
| **Login / Signup** (`login.dart`) | `POST /api/auth/login`, `POST /api/auth/signup` | 로그인, 신규 회원가입, `x-user-id` 세션 저장 |
| **Home** (`home.dart`, `home_smoke_sataus.dart`) | `GET /api/me/summary`, `POST /api/attendance/check-in`, `POST /api/points/claim-milestones`, `POST /api/smoke-logs` | 홈 진입 시 일일 출석 +10P 및 연속 10일마다 +30P, 금연 일수·피한 담배 개비 수·절약 금액·등급·걸음 수/칼로리 표시, 금연 마일스톤 보상 수령, 흡연 기록 |
| **운동추천 (Workout Reco)** (`exercise.dart`, `exercise_dialog.dart`, `exercise_detail.dart`) | `POST /api/recommendations`, `GET /api/exercises`, `POST /api/exercise-logs`, `POST /api/health/records` | 증상, 흡연 욕구 수준(0–10), 시간, 장소, 기구, 체력 및 건강 유의사항에 따른 AI 운동 추천; 운동 완료 자동 인증 및 포인트 적립; 하루 5회 검증 완료 시 +15P 및 FCM 축하 알림 |
| **Ranking** (`ranking.dart`) | `GET /api/rankings?period=weekly|total`, `POST /api/points/claim-milestones` | 주간 / 전체 랭킹, Top 3 시상대, 내 위치 하이라이트; 매주 일요일 22시(KST) 주간 1~3위에 100·70·50P 지급 |
| **MY & Profile** (`my.dart`) | `GET /api/me/summary`, `PUT /api/profile` | 개인 통계, 닉네임, 이메일, 하루 흡연량, 담뱃값, 체력 수준 및 건강 유의사항 업데이트 (`운동추천` 안전 필터와 직접 연동) |
| **Settings** (`setting.dart`) | `GET/PUT /api/settings/notifications`, `POST /api/points/claim-milestones` | 3가지 알림 스위치 동기화, 포인트 조회/수령, 프로필 수정 열기, 로그아웃 |
=========================================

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
| **Ranking** (`ranking.dart`) | `GET /api/rankings?period=weekly\|total`, `POST /api/points/claim-milestones` | Bảng xếp hạng tuần / tổng, podium Top 3, highlight vị trí bản thân; trao 100/70/50 điểm cho hạng 1/2/3 lúc 22:00 KST Chủ Nhật hàng tuần |
| **MY & Profile** (`my.dart`) | `GET /api/me/summary`, `PUT /api/profile` | Thống kê cá nhân, cập nhật nickname, email, số điếu/ngày, giá gói thuốc, mức thể lực & lưu ý sức khỏe (liên kết trực tiếp bộ lọc an toàn của `운동추천`) |
| **Settings** (`setting.dart`) | `GET/PUT /api/settings/notifications`, `POST /api/points/claim-milestones` | Đồng bộ 3 công tắc thông báo, xem/nhận điểm, mở sửa hồ sơ, đăng xuất |
