# KosFinder

Aplikasi Android pencarian dan pengelolaan kos di sekitar kampus.
KosFinder dibangun dengan Flutter, Provider, dan Supabase untuk Versi 1.

## Fitur

### Pencari Kos

- Melihat daftar kos terbaru tanpa login.
- Menampilkan harga, area/alamat, jenis kos, sisa kamar, dan status `Penuh`.
- Mencari kos berdasarkan area/alamat secara case-insensitive.
- Memfilter kos berdasarkan harga maksimal, jenis kos, dan empat fasilitas:
  Wi-Fi, AC, Kamar Mandi Dalam, dan Parkir Motor.
- Melihat detail kos, catatan, fasilitas, dan teks nomor HP/WA pemilik.

### Pemilik Kos

- Daftar dan masuk menggunakan Email serta Kata Sandi.
- Melihat, menambah, mengubah, dan menghapus kos miliknya.
- Mengelola sisa kamar dan memperbarui status `Penuh`.
- Logout dari area pengelolaan kos.

## Teknologi

- Flutter (Android)
- Provider untuk state management
- Supabase Auth dan PostgreSQL
- Supabase Row Level Security (RLS)

## Persyaratan

- Flutter SDK yang mendukung Dart `^3.13.2`
- Proyek Supabase
- Android SDK/emulator atau perangkat Android
- Supabase URL dan anon/publishable key

## Menjalankan Aplikasi

1. Instal dependency:

   ```powershell
   flutter pub get
   ```

2. Terapkan migration database dari `supabase/migrations/001_init.sql` ke proyek Supabase.

3. Jalankan aplikasi dengan konfigurasi Supabase melalui `--dart-define`:

   ```powershell
   flutter run `
     --dart-define=SUPABASE_URL=https://project-ref.supabase.co `
     --dart-define=SUPABASE_ANON_KEY=<anon-or-publishable-key>
   ```

Jangan memasukkan `service_role` key ke aplikasi atau repository.
Kunci hanya disediakan pada waktu build/run dan tidak boleh ditulis langsung ke kode sumber.

## Pengujian

```powershell
flutter analyze
flutter test
```

## Batasan Versi 1

Versi 1 tidak mencakup pembayaran online, chat, tautan WhatsApp eksternal,
ulasan/rating, rekomendasi AI, verifikasi identitas pemilik, peran admin/moderator,
fitur lapor, upload atau tautan foto, peta, verifikasi email wajib, dan lupa kata sandi.

## Dokumentasi

- [PRD](docs/PRD.md)
- [Arsitektur](docs/ARCHITECTURE.md)
- [Daftar Task](docs/TASKS.md)
- [Rencana Pengujian](docs/test-plan.md)
