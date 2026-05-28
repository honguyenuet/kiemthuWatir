# 🤝 Volunteer Hub

## 📖 Giới thiệu

**Volunteer Hub** là một nền tảng quản lý hoạt động tình nguyện được phát triển bởi nhóm chúng tôi. Dự án cung cấp một giải pháp toàn diện để tổ chức, quản lý và tham gia các sự kiện tình nguyện, giúp kết nối những người có chung mục tiêu đóng góp cho cộng đồng.

### ✨ Tính năng chính

- 🎯 **Quản lý sự kiện tình nguyện**: Tạo, chỉnh sửa và quản lý các hoạt động tình nguyện
- 👥 **Đăng ký tham gia**: Người dùng có thể đăng ký và theo dõi các sự kiện quan tâm
- 💬 **Hệ thống tin nhắn**: Giao tiếp real-time giữa người dùng và quản lý viên
- 🔔 **Thông báo**: Nhận thông báo về sự kiện và hoạt động mới
- 📱 **Push Notifications**: Hỗ trợ web push notifications
- 📊 **Dashboard quản lý**: Theo dõi và quản lý người tham gia, sự kiện
- 👍 **Tương tác xã hội**: Like và comment trên bài viết, sự kiện
- 🔐 **Xác thực & Phân quyền**: Hệ thống đăng nhập an toàn với nhiều vai trò (Admin, Manager, User)

## 🛠️ Công nghệ sử dụng

### Backend
- **Laravel 12** - PHP Framework
- **PostgreSQL 16** - Database
- **Laravel Reverb** - WebSocket Server cho real-time
- **Laravel Sanctum** - API Authentication
- **Redis** - Cache và Queue
- **Web Push** - Push notifications

### Frontend
- **Next.js 15.5** - React Framework với Turbopack
- **React 19** - UI Library
- **TypeScript** - Type Safety
- **Tailwind CSS 4** - Styling
- **Chart.js** - Biểu đồ và thống kê
- **Axios** - HTTP Client
- **React Hot Toast** - Notifications
- **React Icons** - Icon Library

### DevOps & Tools
- **Docker & Docker Compose** - Containerization
- **Nginx** - Reverse Proxy
- **pgAdmin** - Database Management
- **Vite** - Build Tool
- **Python** - API Testing Scripts

## 📦 Cài đặt

### Yêu cầu hệ thống

- Docker và Docker Compose
- Node.js 20+ (nếu chạy ngoài Docker)
- PHP 8.2+ và Composer (nếu chạy ngoài Docker)
- PostgreSQL 16+ (nếu chạy ngoài Docker)

### Cài đặt với Docker (Khuyến nghị)

1. **Clone repository**
```bash
git clone <repository-url>
cd pjweb
```

2. **Cấu hình môi trường Backend**
```bash
cd backend
cp .env.example .env
```

Chỉnh sửa file `.env` với thông tin database:
```env
DB_CONNECTION=pgsql
DB_HOST=postgres
DB_PORT=5432
DB_DATABASE=web
DB_USERNAME=bao
DB_PASSWORD=bao12345
```

3. **Khởi động các container**
```bash
cd ../docker
docker-compose up -d
```

Docker sẽ tự động:
- Cài đặt dependencies cho backend và frontend
- Khởi động Laravel backend trên port 8000
- Khởi động Next.js frontend trên port 3000
- Khởi động PostgreSQL trên port 5432
- Khởi động pgAdmin trên port 5050
- Khởi động Laravel Reverb WebSocket trên port 8080

4. **Chạy migration và seeder**
```bash
docker exec -it laravel_app php artisan migrate --seed
```

5. **Truy cập ứng dụng**
- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- pgAdmin: http://localhost:5050 (Email: admin@admin.com, Password: admin123456)
- WebSocket: ws://localhost:8080

### Cài đặt thủ công (Development)

#### Backend

```bash
cd backend

# Cài đặt dependencies
composer install

# Tạo file .env
cp .env.example .env

# Generate application key
php artisan key:generate

# Chạy migrations
php artisan migrate --seed

# Khởi động server
php artisan serve
```

#### Frontend

```bash
cd frontend

# Cài đặt dependencies
npm install

# Chạy development server
npm run dev
```

## 🚀 Sử dụng

### Khởi động dự án

```bash
# Khởi động tất cả services
cd docker
docker-compose up -d

# Xem logs
docker-compose logs -f

# Dừng tất cả services
docker-compose down
```

### Các lệnh hữu ích

#### Backend

```bash
# Vào container Laravel
docker exec -it laravel_app bash

# Chạy migrations
docker exec -it laravel_app php artisan migrate

# Rollback migrations
docker exec -it laravel_app php artisan migrate:rollback

# Chạy seeder
docker exec -it laravel_app php artisan db:seed

# Clear cache
docker exec -it laravel_app php artisan cache:clear
docker exec -it laravel_app php artisan config:clear
docker exec -it laravel_app php artisan route:clear

# Xem routes
docker exec -it laravel_app php artisan route:list
```

#### Frontend

```bash
# Vào container Next.js
docker exec -it nextjs_app sh

# Build production
docker exec -it nextjs_app npm run build

# Khởi động production server
docker exec -it nextjs_app npm start
```

#### Database

```bash
# Backup database
docker exec pj_postgres pg_dump -U bao web > backup.sql

# Restore database
cat backup.sql | docker exec -i pj_postgres psql -U bao -d web

# Kết nối PostgreSQL CLI
docker exec -it pj_postgres psql -U bao -d web
```

## 📊 Cấu trúc dự án

```
pjweb/
├── backend/                 # Laravel Backend
│   ├── app/
│   │   ├── Http/
│   │   │   └── Controllers/ # API Controllers
│   │   ├── Models/          # Eloquent Models
│   │   ├── Services/        # Business Logic
│   │   └── Repositories/    # Data Access Layer
│   ├── database/
│   │   ├── migrations/      # Database Migrations
│   │   └── seeders/         # Database Seeders
│   ├── routes/              # API Routes
│   └── tests/               # Unit & Feature Tests
│
├── frontend/                # Next.js Frontend
│   ├── src/
│   │   ├── components/      # React Components
│   │   ├── pages/           # Next.js Pages
│   │   ├── styles/          # CSS & Tailwind
│   │   └── utils/           # Utility Functions
│   └── public/              # Static Assets
│
├── docker/                  # Docker Configuration
│   └── docker-compose.yml   # Services Definition
│
├── nginx/                   # Nginx Configuration
│   └── default.conf
│
└── api_test/                # API Testing
    ├── suites/              # Test Suites
    └── reports/             # Test Reports
```

## 🧪 Testing

### API Testing

Dự án có sẵn bộ test suite cho API:

```bash
cd api_test

# Chạy tất cả test suites
python run_all_suites.py

# Chạy test performance
python run_bench_and_report.py

# Validate test suites
python validate_suites.py
```

### Test Suites có sẵn:
- `test_suite_1_basic.yaml` - Basic API Tests
- `test_suite_2_content.yaml` - Content Tests
- `test_suite_3_concurrency.yaml` - Concurrency Tests
- `test_suite_4_performance.yaml` - Performance Tests
- `test_suite_5_retry.yaml` - Retry Logic Tests
- `test_suite_6_performance_sync.yaml` - Sync Performance
- `test_suite_7_performance_async.yaml` - Async Performance

## 📝 API Endpoints

### Authentication
- `POST /api/register` - Đăng ký tài khoản
- `POST /api/login` - Đăng nhập
- `POST /api/logout` - Đăng xuất
- `GET /api/user` - Lấy thông tin user hiện tại

### Events
- `GET /api/events` - Danh sách sự kiện
- `GET /api/events/{id}` - Chi tiết sự kiện
- `POST /api/events` - Tạo sự kiện mới (Manager/Admin)
- `PUT /api/events/{id}` - Cập nhật sự kiện (Manager/Admin)
- `DELETE /api/events/{id}` - Xóa sự kiện (Manager/Admin)

### Join Events
- `POST /api/join-events` - Đăng ký tham gia sự kiện
- `GET /api/join-events` - Danh sách sự kiện đã đăng ký
- `DELETE /api/join-events/{id}` - Hủy đăng ký

### Posts & Comments
- `GET /api/posts` - Danh sách bài viết
- `POST /api/posts` - Tạo bài viết mới
- `POST /api/posts/{id}/like` - Like bài viết
- `DELETE /api/posts/{id}/unlike` - Unlike bài viết

### Messages
- `GET /api/messages` - Lấy tin nhắn
- `POST /api/messages` - Gửi tin nhắn
- `GET /api/messages/conversations` - Danh sách cuộc trò chuyện

### Notifications
- `GET /api/notifications` - Danh sách thông báo
- `POST /api/notifications/mark-read/{id}` - Đánh dấu đã đọc
- `POST /api/push-subscriptions` - Đăng ký push notifications

## 🔐 Vai trò người dùng

### User (Người dùng)
- Xem và tìm kiếm sự kiện
- Đăng ký tham gia sự kiện
- Like và comment bài viết
- Nhận thông báo
- Gửi tin nhắn

### Manager (Quản lý)
- Tất cả quyền của User
- Tạo và quản lý sự kiện
- Phê duyệt người tham gia
- Quản lý bài viết

### Admin (Quản trị viên)
- Tất cả quyền của Manager
- Quản lý người dùng
- Phân quyền
- Xem thống kê hệ thống

## 🌐 WebSocket & Real-time

Dự án sử dụng Laravel Reverb cho các tính năng real-time:

- **Tin nhắn**: Chat real-time giữa users
- **Thông báo**: Push notifications tức thì
- **Cập nhật sự kiện**: Thông báo khi có sự kiện mới
- **Trạng thái online**: Hiển thị user đang online

## 🗄️ Database

### Các bảng chính:

- `users` - Thông tin người dùng
- `events` - Sự kiện tình nguyện
- `join_events` - Đăng ký tham gia sự kiện
- `posts` - Bài viết
- `likes` - Like bài viết/sự kiện
- `comments` - Bình luận
- `messages` - Tin nhắn
- `notifications` - Thông báo
- `push_subscriptions` - Push notification subscriptions

### Database Backups

Dự án có sẵn các file backup và migration scripts trong folder `docker/`.

## 🔧 Troubleshooting

### Lỗi kết nối database
```bash
# Kiểm tra container đang chạy
docker ps

# Kiểm tra logs
docker-compose logs postgres

# Restart containers
docker-compose restart
```

### Lỗi permission (Linux/Mac)
```bash
# Fix permissions cho backend
sudo chown -R $USER:$USER backend/storage
sudo chmod -R 775 backend/storage
```

### Clear cache khi gặp lỗi
```bash
# Backend
docker exec -it laravel_app php artisan optimize:clear

# Frontend
docker exec -it nextjs_app rm -rf .next
docker-compose restart frontend
```

## 👥 Đóng góp

Dự án này được phát triển bởi nhóm của chúng tôi. Nếu bạn muốn đóng góp:

1. Fork repository
2. Tạo branch mới (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Mở Pull Request

## 📄 License

Dự án này được phát triển cho mục đích học tập và phi thương mại.

## 📧 Liên hệ

Nếu bạn có bất kỳ câu hỏi nào về dự án, vui lòng liên hệ với chúng tôi.

---

**Made with ❤️ by Our Team**
