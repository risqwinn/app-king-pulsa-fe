# King Pulsa

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


👑 King Pulsa
Aplikasi mobile pulsa & transaksi digital berbasis Flutter.

Fitur
User

Register & Login dengan JWT
Upload foto profil (avatar) saat register atau edit profil
Edit profil: nama, nomor telepon, password, avatar
Lihat saldo wallet real-time dari API
Top Up saldo via Transfer Bank / QRIS

Polling otomatis setiap 5 detik
Saldo bertambah otomatis saat admin approve, tanpa refresh manual
Notifikasi dialog muncul otomatis saat status berubah


Beli produk (pulsa, paket data, PLN, dll)

Pilih kategori → pilih operator → pilih produk → input nomor HP
Kategori PLN langsung ke produk, tanpa pilih operator


Riwayat transaksi produk (refresh otomatis saat pindah tab)
Riwayat top up (refresh otomatis saat pindah tab)
Logout dengan konfirmasi dialog

Admin

Dashboard dengan chart bar transaksi per jam hari ini
Top 5 produk terlaris hari ini dengan progress bar
Kelola Kategori: tambah, edit, hapus, upload icon
Kelola Operator: tambah, edit, hapus, upload logo
Kelola Produk: tambah, edit, hapus
Kelola Top Up: approve / reject dengan konfirmasi, filter by status
Kelola Transaksi: success / failed dengan konfirmasi, filter by status
Wallet User: list semua wallet, export PDF & Excel

Langkah - langkah
Prasyarat — Flutter SDK, Developer Mode
Buat project — flutter create
Konfigurasi Android — minSdk 21
Tambah packages — semua dependency + tabel kegunaannya
Buat struktur folder — semua folder lib/
Buat Utils — color.dart dan storage.dart
Buat Models — tabel ringkasan semua model dan field-nya
Buat Services — tabel semua method + endpoint per service
Buat Widgets — custom button, text field, footer
Halaman Auth — login dan signup
Halaman User — home, profil, top up, pembayaran, riwayat
Halaman Admin — dashboard, CRUD, approve/reject, export
Konfigurasi main.dart — entry point aplikasi