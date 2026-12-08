
# Air Quality App

Aplikasi mobile berbasis Flutter untuk memantau kualitas udara berdasarkan kota yang dicari pengguna. Aplikasi mengambil data kualitas udara secara real-time melalui WAQI (World Air Quality Index) API.

## Fitur Utama

- Mencari kualitas udara berdasarkan nama kota.
- Menampilkan nilai Air Quality Index (AQI).
- Menampilkan kategori kualitas udara.
- Menampilkan polutan dominan.
- Menampilkan detail polutan PM2.5, PM10, NO2, dan O3.
- Menampilkan waktu pembaruan data.
- Menyimpan kota terakhir yang dicari.
- Menyimpan hingga lima riwayat pencarian terakhir.
- Memungkinkan pengguna mencari kembali kota dari riwayat.
- Menampilkan status loading dan pesan error ketika data gagal dimuat.
- Menyediakan fitur untuk mencoba kembali pencarian.

## Teknologi yang Digunakan

- **Flutter** — framework pengembangan aplikasi.
- **Dart** — bahasa pemrograman.
- **WAQI API** — sumber data kualitas udara.
- **HTTP** — komunikasi dengan REST API.
- **SharedPreferences** — penyimpanan data lokal.

## Struktur Proyek

```text
lib/
├── models/
│   └── air_quality.dart
├── screens/
│   └── home_screen.dart
├── services/
│   ├── waqi_api_service.dart
│   └── city_preferences_service.dart
└── main.dart

test/
├── air_quality_test.dart
└── widget_test.dart
```

## Konfigurasi API

Aplikasi menggunakan WAQI API yang membutuhkan token.

1. Daftar dan dapatkan token API melalui [WAQI API](https://aqicn.org/data-platform/token).
2. Buat file bernama `env.json` di direktori utama proyek.
3. Masukkan token API dengan format berikut:

```json
{
  "WAQI_TOKEN": "MASUKKAN_TOKEN_API_KAMU"
}
```

**Penting:** Jangan mengunggah `env.json` ke GitHub karena file tersebut berisi token API pribadi. File ini sudah dimasukkan ke `.gitignore`.

## Cara Menjalankan Aplikasi

Pastikan Flutter sudah terpasang, kemudian jalankan perintah berikut di terminal:

1. Clone repository:

```bash
git clone https://github.com/GSsolo/Air-Quality-App.git
```

2. Masuk ke direktori proyek:

```bash
cd Air-Quality-App
```

3. Instal dependencies:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run --dart-define-from-file=env.json
```

## Pengujian

Untuk memeriksa kualitas kode:

```bash
flutter analyze
```

Untuk menjalankan pengujian:

```bash
flutter test
```

## Sumber Data

Data kualitas udara diperoleh dari [World Air Quality Index (WAQI)](https://aqicn.org/).

Ketersediaan data bergantung pada stasiun pemantauan kualitas udara yang tersedia untuk setiap kota.

---

**Air Quality App** — Flutter Mobile Application Project.
