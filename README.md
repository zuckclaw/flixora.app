# Flixora - Movie Booking Application

Selamat datang di repository Flixora! 🎬

Flixora adalah aplikasi pemesanan tiket bioskop yang dibangun menggunakan **Flutter** untuk aplikasi mobile dan **Django REST Framework** sebagai sistem backend. Proyek ini mencakup fitur autentikasi, manajemen profil, riwayat pesanan, serta manajemen film dan pesanan oleh admin.

---

## 🚀 Features

- **User Authentication**: Login and registration system.
- **Movie Catalog**: Browse current and upcoming movies.
- **Booking System**: Select showtimes and book seats.
- **Order History**: View all previous ticket purchases.
- **Admin Dashboard**: Manage movies, update showtimes, and confirm orders.
- **Responsive Profile**: Multi-platform profile management.

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Django & Django REST Framework (Python)
- **Database**: SQLite (Development)
- **State Management**: Provider (Flutter)

## 📁 Project Structure

```text
flixora_app/
├── flixora_backend/    # Django Backend Source
├── front_end/          # Flutter Frontend Source
└── README.md           # Root Documentation
```

## ⚙️ Setup Instructions

### 1. Backend Setup (Django)

1. Navigate to the backend directory:
   ```bash
   cd flixora_backend
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run migrations:
   ```bash
   python manage.py migrate
   ```
4. Start the development server:
   ```bash
   python manage.py runserver
   ```

### 2. Frontend Setup (Flutter)

1. Navigate to the frontend directory:
   ```bash
   cd front_end
   ```
2. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```
3. Create a `.env` file (if required) and configure your API URL:
   > [!IMPORTANT]
   > Jika ingin mencoba di ponsel asli, gunakan IP Local komputer (misal: `http://192.168.1.10:8000/api/`) bukan `127.0.0.1`.
   ```env
   BASE_URL=http://127.0.0.1:8000/api/
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### 3. Build for Android (APK)

Untuk menghasilkan file yang bisa diinstal di ponsel Android:

1. Jalankan perintah build:
   ```bash
   flutter build apk --release
   ```
2. File APK akan berada di folder:
   `front_end/build/app/outputs/flutter-apk/app-release.apk`
3. Pindahkan file tersebut ke ponsel dan instal secara manual.

---

### 🛠️ Troubleshooting: Koneksi ke Backend dari HP Asli

Jika aplikasi "Loading terus" atau tidak bisa konek ke API saat dijalankan di HP asli:

1. **Gunakan IP Local**: HP kamu tidak bisa membaca `localhost` atau `127.0.0.1`. Gunakan IP Address komputer kamu (contoh: `10.10.18.15`).
2. **Koneksi Wi-Fi**: Pastikan HP dan Komputer terhubung ke **jaringan Wi-Fi yang sama**.
3. **Run Django on All Interfaces**: Jalankan backend agar bisa diakses dari perangkat lain:
   ```bash
   python manage.py runserver 0.0.0.0:8000
   ```
4. **Update .env**: Pastikan file `front_end/.env` sudah menggunakan IP komputer tersebut, lalu **Build Ulang** APK-nya.

---


## 📄 API Documentation

Once the backend is running, you can access the interactive API documentation at:
- **Swagger UI**: `http://127.0.0.1:8000/swagger/`
- **Redoc**: `http://127.0.0.1:8000/redoc/`

---

## 👤 Admin Credentials (Default)
- **Email**: `flixora@support.id`
- **Password**: `Admin123`

---

Developed with love for the movie community.
