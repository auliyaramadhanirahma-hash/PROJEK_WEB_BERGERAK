# R.A.R Production — Event Organizer Mobile App

Aplikasi *mobile* berbasis Flutter untuk pemesanan jasa *Event Organizer* (**R.A.R Production**). Proyek ini merupakan implementasi MVP dari rancangan antarmuka `Event Organizer.fig` dengan fokus pada alur pelanggan (*customer*).

**Pengembang:** Rahma Auliya Ramadhani  
**Repositori:** `auliyaramadhanirahma-hash/PROJEK_WEB_BERGERAK`  
**Platform:** Android (Flutter, Material 3)

---

## Fitur Utama
- **Beranda:** *Hero banner* R.A.R Production, ringkasan acara mendatang, dan navigasi kategori layanan.
- **Katalog & Filter Paket:** Daftar paket acara dengan filter kategori (*Pernikahan*, *Konser*, *Lainnya*).
- **Detail Paket:** Informasi harga, kapasitas tamu, durasi acara, dan rincian fasilitas.
- **Pemesanan & Pembayaran DP 50%:** Formulir pemesanan bertahap (*01 Detail* → *02 Pembayaran* → *03 Konfirmasi*), kalkulasi otomatis uang muka 50%, dan tombol salin nomor rekening contoh (BCA).
- **Status & Riwayat Pesanan:** Pelacakan status pembayaran dan pemisahan tab pesanan *Mendatang* serta *Selesai*.
- **Galeri & Profil:** Portofolio karya dan pembaruan data profil pengguna.
- **Penyimpanan Lokal:** Data profil dan daftar pesanan disimpan secara lokal dalam format JSON (`rar_eo_mvp.json` via `dart:io`).

---

## Struktur Proyek
```text
rar_event_app/
├── lib/
│   ├── main.dart              # Entry point (RarEventApp), navigasi 4 tab, & persistensi JSON lokal
│   ├── models_eo.dart         # Model data PaketAcara, PesananEvent, & formatRupiah()
│   └── booking_flow_page.dart # Alur detail paket, form booking, pembayaran DP, & status pesanan
├── test/
│   └── widget_test.dart       # Pengujian dasar rendering RarEventApp
└── pubspec.yaml
```

---

## Menjalankan Proyek
Pastikan Flutter SDK sudah terpasang, lalu jalankan perintah berikut di direktori proyek:

```bash
flutter pub get
flutter analyze
flutter run
```

Untuk membuat *file* APK *debug*:
```bash
flutter build apk --debug
```

---

## Catatan Ruang Lingkup
Versi MVP ini berfokus pada alur pelanggan (*customer app*) dengan penyimpanan data lokal. Panel *admin dashboard* (10 layar), integrasi *payment gateway*, unggah bukti transfer ke server, dan notifikasi *push* merupakan rencana pengembangan lanjutan.
