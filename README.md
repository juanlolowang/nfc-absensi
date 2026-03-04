# Sistem Absensi Mahasiswa Berbasis NFC

![Laravel](https://img.shields.io/badge/Backend-Laravel%2011-red) ![Flutter](https://img.shields.io/badge/Mobile-Flutter%203.x-blue) ![SQLite](https://img.shields.io/badge/DB-SQLite-green)

Sistem presensi mahasiswa menggunakan teknologi **NFC** pada perangkat Android. Mahasiswa cukup menempelkan kartu NFC (KTM / stiker) ke smartphone untuk melakukan absensi secara otomatis.

---

## Struktur Proyek

```
scratch/
├── nfc-absensi-backend/     # Laravel 11 REST API
└── nfc_absensi_mobile/      # Flutter Android App
```

---

## 🖥️ Backend (Laravel 11)

### Setup & Jalankan

```bash
cd nfc-absensi-backend

# Install dependencies
composer install

# Copy environment
cp .env.example .env
php artisan key:generate

# Migrate & seed (sudah ada demo data)
php artisan migrate:fresh --seed

# Jalankan server
php artisan serve  # → http://localhost:8000
```

### Demo Accounts

| Role       | Email                      | Password   |
|------------|----------------------------|------------|
| Admin      | <admin@absensi.test>         | password   |
| Dosen      | <dosen@absensi.test>         | password   |
| Mahasiswa  | <mahasiswa1@absensi.test>    | password   |

### API Endpoints

| Method | Endpoint                           | Role       | Deskripsi               |
|--------|------------------------------------|------------|-------------------------|
| POST   | `/api/v1/auth/login`               | Public     | Login & dapat token     |
| GET    | `/api/v1/auth/me`                  | All        | Profil user             |
| POST   | `/api/v1/auth/logout`              | All        | Logout                  |
| GET    | `/api/v1/mahasiswa/jadwal`         | Mahasiswa  | Jadwal hari ini         |
| POST   | `/api/v1/mahasiswa/absen`          | Mahasiswa  | Submit absensi via NFC  |
| GET    | `/api/v1/mahasiswa/riwayat`        | Mahasiswa  | Riwayat absensi         |
| GET    | `/api/v1/dosen/mata-kuliah`        | Dosen      | Daftar mata kuliah      |
| GET    | `/api/v1/dosen/absensi/{id}`       | Dosen      | Rekap absensi per sesi  |
| GET    | `/api/v1/admin/dashboard`          | Admin      | Statistik               |
| POST   | `/api/v1/admin/mahasiswas`         | Admin      | Tambah mahasiswa        |
| POST   | `/api/v1/admin/nfc-tags`           | Admin      | Daftarkan NFC tag       |
| POST   | `/api/v1/admin/jadwals`            | Admin      | Tambah jadwal           |

### Contoh: Submit Absensi

```bash
curl -X POST http://localhost:8000/api/v1/mahasiswa/absen \
  -H "Authorization: Bearer {TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"nfc_uid": "04:AB:CD:EF:12:34"}'
```

---

## 📱 Mobile App (Flutter)

### Setup

```bash
cd nfc_absensi_mobile

# Install packages
flutter pub get

# Jalankan di Android emulator/device
flutter run
```

> **Penting:** Ubah URL backend di `lib/services/auth_service.dart`:  
>
> - **Emulator Android:** `http://10.0.2.2:8000/api/v1`  
> - **Device fisik:** `http://192.168.X.X:8000/api/v1` (IP komputer di LAN)

### Fitur Mobile

| Screen                   | Role      | Deskripsi                                      |
|--------------------------|-----------|------------------------------------------------|
| Login Screen             | Semua     | Login dengan email & password                  |
| Dashboard Mahasiswa      | Mahasiswa | Jadwal hari ini + tombol "Absen Sekarang"       |
| Scan NFC Screen          | Mahasiswa | Animasi pulse, baca UID NFC, kirim ke API       |
| Riwayat Absensi          | Mahasiswa | List semua absensi dengan status berwarna       |
| Dashboard Dosen          | Dosen     | Daftar mata kuliah & jadwal                     |
| Rekap Absensi            | Dosen     | Rekap per sesi dengan date picker               |

### Logika Absensi NFC

1. Mahasiswa buka app → Dashboard → **Absen Sekarang**
2. App membuka NFC reader (animasi pulse)
3. Mahasiswa tap kartu NFC ke HP
4. App baca UID kartu → kirim ke `POST /mahasiswa/absen`
5. Backend validasi: tag terdaftar? hari sesuai? jam dalam range?
6. Status **Hadir** (< toleransi) / **Terlambat** (> toleransi)
7. Hasil tampil di screen

### Permissions Android (AndroidManifest.xml)

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="true" />
<uses-permission android:name="android.permission.INTERNET" />
```

---

## 🗃️ Database Schema

```
users              → id, name, email, password, role
mahasiswas         → id, user_id, nim, prodi, angkatan
dosens             → id, user_id, nip, prodi
mata_kuliahs       → id, kode, nama, sks, dosen_id, semester
jadwals            → id, mata_kuliah_id, hari, jam_mulai, jam_selesai, ruangan, toleransi_menit
nfc_tags           → id, uid, jadwal_id, label, aktif
absensis           → id, mahasiswa_id, jadwal_id, waktu_scan, status, latitude, longitude, nfc_uid
```

---

## 🔑 Menambah NFC Tag Baru (via API)

```bash
# Login sebagai admin
curl -X POST http://localhost:8000/api/v1/admin/nfc-tags \
  -H "Authorization: Bearer {ADMIN_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"uid": "04:XX:YY:ZZ:AB:CD", "jadwal_id": 1, "label": "Ruang Lab B"}'
```

---

## Produksi (MySQL)

Ubah `.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=absensi_nfc
DB_USERNAME=root
DB_PASSWORD=your_password
```
