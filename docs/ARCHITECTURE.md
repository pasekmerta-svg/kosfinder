# Arsitektur Aplikasi: KosFinder (Versi 1)

## 1. Komponen & Tugasnya (`Screen - Provider - Repository - Supabase`)

Semua layar mengikuti aliran satu arah: **Screen** merender UI & menangkap aksi pengguna → **Provider** (`ChangeNotifier`) mengelola state (`loading`, `data`, `error`) → **Repository** memanggil API **Supabase**.

| Lapisan | Komponen | Tugas Utama | Story |
| :--- | :--- | :--- | :--- |
| **Config** | `AppConfig` | Membaca `SUPABASE_URL` & `SUPABASE_ANON_KEY` dari `--dart-define` saat inisialisasi `Supabase`. | `US01`–`US06` |
| **Model** | `Kos` | Representasi entitas kos (`fromJson`/`toJson`) termasuk status `Penuh` bila `sisaKamar == 0`. | `US01`–`US06` |
| **Repository** | `KosRepository` | Kueri daftar kos terbaru, filter area/harga/jenis/fasilitas (AND), detail kos, serta `insert`/`update`/`delete` ke tabel `kos`. | `US01`–`US03`, `US05`–`US06` |
| **Repository** | `AuthRepository` | Membungkus `Supabase.auth` untuk `signUp`, `signInWithPassword`, `signOut`, dan membaca `currentUser`. | `US04`–`US06` |
| **Provider** | `KosListProvider` | State daftar publik, kata kunci area, filter aktif, loading, empty, dan pesan error koneksi. | `US01`–`US03` |
| **Provider** | `AuthProvider` | State autentikasi pemilik (`currentUser`, loading, error) untuk daftar, masuk, dan logout. | `US04` |
| **Provider** | `OwnerKosProvider` | State daftar kos milik pemilik aktif serta operasi tambah, ubah, dan *hard delete*. | `US05`, `US06` |

## 2. Daftar Layar & Alur Navigasi

- **Daftar Layar:**
  1. `KosListScreen` (`US01`, `US02`): Beranda publik berisi daftar kos teks/ikon (urut terbaru, label `Penuh` bila `sisaKamar == 0`), input cari area (*case-insensitive*), filter harga maksimal (`maks Rp...`), jenis (`Putra`/`Putri`/`Campur`), dan 4 fasilitas (`Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor` dengan logika AND), serta tombol ke Kelola Kos & About.
  2. `KosDetailScreen` (`US03`): Detail lengkap kos, catatan opsional, dan teks nomor HP/WA pemilik (tanpa tautan eksternal).
  3. `OwnerAuthScreen` (`US04`): Form Email & Kata Sandi (min. 6 karakter) untuk Daftar dan Masuk.
  4. `OwnerKosListScreen` (`US04`, `US06`): Daftar kos milik pemilik login, tombol *Logout*, Tambah, Ubah, dan Hapus (dengan dialog konfirmasi).
  5. `KosFormScreen` (`US05`, `US06`): Form tambah/ubah kos (field wajib, 4 pilihan fasilitas tetap, catatan opsional).
  6. `AboutScreen` (Ketentuan `AGENTS.md`): Menampilkan info aplikasi dan identitas `2415051096 - MADE PASEK MERTA SUJATI`.
- **Alur Navigasi:**
  - `KosListScreen` → ketuk kos → `KosDetailScreen` (`US01`, `US03`)
  - `KosListScreen` → menu About → `AboutScreen`
  - `KosListScreen` → tombol Kelola Kos → `OwnerAuthScreen` (jika belum login) atau langsung `OwnerKosListScreen` (jika sudah login) (`US04`)
  - `OwnerAuthScreen` → Daftar/Masuk sukses → `OwnerKosListScreen` (`US04`)
  - `OwnerKosListScreen` → *Logout* → kembali ke `KosListScreen` (`US04`)
  - `OwnerKosListScreen` → Tambah/Ubah → `KosFormScreen` → Simpan → kembali ke `OwnerKosListScreen` (`US05`, `US06`)

## 3. Rencana Database (`public.kos`)

Menggunakan **1 tabel** `public.kos` yang berelasi **N:1** ke `auth.users(id)` milik Supabase Auth (`owner_id`).

- **Kolom Tabel `public.kos`:**
  - `id` (`uuid`, PK, `gen_random_uuid()`)
  - `owner_id` (`uuid`, NOT NULL, FK → `auth.users(id)` `ON DELETE CASCADE`, default `auth.uid()`)
  - `nama` (`text`, NOT NULL, tidak kosong)
  - `area_alamat` (`text`, NOT NULL, tidak kosong)
  - `harga_bulanan` (`integer`, NOT NULL, `CHECK (harga_bulanan > 0)`)
  - `jenis_kos` (`text`, NOT NULL, `CHECK (jenis_kos IN ('Putra', 'Putri', 'Campur'))`)
  - `sisa_kamar` (`integer`, NOT NULL, `CHECK (sisa_kamar >= 0)`)
  - `fasilitas` (`text[]`, NOT NULL, default `'{}'`, subset dari `Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`)
  - `catatan` (`text`, nullable / opsional)
  - `nomor_hp_wa` (`text`, NOT NULL, tidak kosong)
  - `created_at` & `updated_at` (`timestamptz`, NOT NULL, default `now()`)
- **Aturan Akses (Row Level Security / RLS):**
  - **Melihat (`SELECT`):** `anon` dan `authenticated` boleh membaca semua baris (`USING (true)`) (`US01`–`US03`, `US06`).
  - **Menambah (`INSERT`):** Hanya `authenticated` dengan `auth.uid() = owner_id` (`US05`).
  - **Mengubah (`UPDATE`):** Hanya `authenticated` pemilik baris (`auth.uid() = owner_id`) (`US06`).
  - **Menghapus (`DELETE`):** Hanya `authenticated` pemilik baris (`auth.uid() = owner_id`) (`US06`).

## 4. Konfigurasi Lingkungan

- URL dan `anon` key Supabase **tidak pernah ditulis** di kode sumber.
- Keduanya dibaca saat compile/run melalui `const String.fromEnvironment('SUPABASE_URL')` dan `const String.fromEnvironment('SUPABASE_ANON_KEY')`.
- Perintah lokal: `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (atau `--dart-define-from-file=.env`, karena `.env` sudah masuk `.gitignore`).
- `service_role` key dilarang keras ada di proyek Flutter.

## 5. Cara Rilis (Build APK & GitHub Release)

1. Pastikan `flutter analyze` bersih dan `flutter test` seluruhnya lulus.
2. Build APK rilis:
   `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
3. Verifikasi file `build/app/outputs/flutter-apk/app-release.apk` pada perangkat/emulator Android.
4. Buat *tag* rilis (mis. `v1.0.0`) dan unggah `app-release.apk` ke **GitHub Releases**.

## 6. Package yang Dibutuhkan

| Package | Alasan Penggunaan | Story |
| :--- | :--- | :--- |
| `provider` | State management ringan (`ChangeNotifier`) sesuai aturan `AGENTS.md`. | `US01`–`US06` |
| `supabase_flutter` | Klien resmi Flutter untuk Supabase Auth dan kueri PostgreSQL/RLS tabel `kos`. | `US01`–`US06` |

*(Catatan: sesuai `AGENTS.md`, penambahan `provider` dan `supabase_flutter` ke `pubspec.yaml` dilakukan setelah persetujuan pengguna pada task implementasi terkait.)*

