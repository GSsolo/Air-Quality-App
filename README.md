# Air Quality App 🌫️

Aplikasi mobile berbasis Flutter untuk memantau kualitas udara berdasarkan kota yang dipilih pengguna. Aplikasi ini dirancang untuk menampilkan informasi Air Quality Index (AQI) agar pengguna dapat memahami kondisi kualitas udara di suatu wilayah.

Proyek ini dikembangkan sebagai bagian dari tugas Evaluasi Pembelajaran Pemrograman Mobile.

## 🎯 Tujuan

- Memberikan informasi kualitas udara berdasarkan lokasi atau nama kota.
- Membantu pengguna memahami tingkat kualitas udara melalui nilai dan kategori AQI.
- Menyediakan informasi polutan udara yang relevan.

## ✨ Planned Features

Fitur yang direncanakan untuk dikembangkan:

- [ ] Mencari kualitas udara berdasarkan nama kota.
- [ ] Mengambil data AQI melalui REST API.
- [ ] Menampilkan nilai AQI dan kategori kualitas udara.
- [ ] Menampilkan informasi polutan, termasuk PM2.5.
- [ ] Menampilkan waktu pembaruan data.
- [ ] Menyediakan indikator loading dan penanganan error.
- [ ] Menyimpan riwayat pencarian kota secara lokal.

## 🛠️ Technologies

Teknologi yang akan digunakan dalam pengembangan aplikasi:

- **Flutter** — Framework untuk membangun aplikasi mobile.
- **Dart** — Bahasa pemrograman.
- **WAQI API** — Sumber data kualitas udara.
- **HTTP** — Untuk melakukan HTTP request ke REST API.
- **SharedPreferences** — Untuk menyimpan data sederhana secara lokal.

## 📁 Project Structure

Struktur direktori akan dikembangkan secara bertahap:

```text
lib/
├── config/
│   └── api_config.dart
├── models/
│   └── air_quality.dart
├── screens/
│   └── home_screen.dart
├── services/
│   ├── aqi_service.dart
│   └── storage_service.dart
└── main.dart
```

## 🚀 Getting Started

### Prerequisites

Pastikan perangkat pengembangan sudah memiliki:

- Flutter SDK
- Dart SDK
- Visual Studio Code atau IDE lainnya
- Android Emulator atau perangkat Android

### Installation

1. Clone repository:

   ```bash
   git clone https://github.com/GSsolo/Air-Quality-App.git
   ```

2. Masuk ke direktori proyek:

   ```bash
   cd Air-Quality-App
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

## 🔑 API Configuration

Aplikasi direncanakan menggunakan **World Air Quality Index (WAQI) API**.

Untuk memperoleh API token, kunjungi:

https://aqicn.org/data-platform/token/

Token API akan disimpan dalam file konfigurasi lokal dan tidak boleh diunggah ke repository publik.

## 📌 Development Status

<text>Project status: Initial Development</text>

Aplikasi sedang dikembangkan secara bertahap, mulai dari inisialisasi proyek, pembuatan antarmuka, integrasi API, hingga implementasi penyimpanan data lokal.

## 👨‍💻 Developer

**Putra Adnan**  
Informatika  
Universitas Hasanuddin

---

*Developed with Flutter & Dart.*
