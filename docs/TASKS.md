# Daftar Task Implementasi: KosFinder (Versi 1)

Dokumen ini memecah implementasi KosFinder menjadi task kecil terurut mengikuti prinsip **solusi paling sederhana** (`Screen - Provider - Repository - Supabase`) sesuai [`PRD.md`](./PRD.md), [`ARCHITECTURE.md`](./ARCHITECTURE.md), dan [`AGENTS.md`](../AGENTS.md).

**Aturan Umum Setiap Task (DoD):**
- Kerjakan **satu task per permintaan** dan **satu task satu commit** (`feat(Txx): ...`).
- Jangan menambah package di `pubspec.yaml` tanpa persetujuan eksplisit pengguna.
- Setiap task selesai hanya jika `flutter analyze` bersih, `flutter test` lulus, aplikasi diverifikasi di device/emulator (untuk task UI/integrasi), dan bagian yang belum diuji dilaporkan secara jujur.

---

## Slice 1 — Fondasi, Daftar Kos Publik, Detail Kos, dan About

### T01 — Setup Dependensi, `AppConfig`, dan Inisialisasi Supabase
1. **ID & Nama Task:** `T01` — Setup Dependensi, `AppConfig`, dan Inisialisasi Supabase
2. **User Story / AC Terkait:** Fondasi `US01`–`US06` (konfigurasi `--dart-define` tanpa *hardcoded key* & tanpa `service_role` key)
3. **File yang Dibuat/Diubah:**
   - `pubspec.yaml` *(menambah `provider` dan `supabase_flutter` setelah persetujuan pengguna)*
   - `lib/config/app_config.dart` *(baru)*
   - `lib/main.dart` *(diubah)*
   - `test/widget_test.dart` *(disesuaikan)*
4. **Kriteria Selesai:**
   - `AppConfig` membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` via `const String.fromEnvironment(...)` tanpa key tertulis di kode.
   - `main.dart` menginisialisasi `Supabase.initialize` dan menampilkan kerangka `MaterialApp` awal.
   - `flutter analyze` bersih dan `flutter test` lulus.
   - Aplikasi berhasil dijalankan di device/emulator dengan `--dart-define`.

---

### T02 — Model `Kos` dan `KosRepository` Baca Data Publik
1. **ID & Nama Task:** `T02` — Model `Kos` dan `KosRepository` Baca Data Publik
2. **User Story / AC Terkait:** `US01-AC1`, `US01-AC2`, `US01-AC3`, `US03-AC1`, `US03-AC2`
3. **File yang Dibuat/Diubah:**
   - `lib/models/kos.dart` *(baru)*
   - `lib/repositories/kos_repository.dart` *(baru)*
   - `test/models/kos_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - Model `Kos` memiliki `fromJson`/`toJson`, helper status `Penuh` (`sisaKamar == 0`), serta daftar konstanta jenis kos (`Putra`, `Putri`, `Campur`) dan 4 fasilitas tetap (`Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`).
   - `KosRepository` menyediakan metode baca daftar kos publik urut `created_at` terbaru dan baca detail kos berdasarkan `id` (mengembalikan `null` jika tidak ditemukan).
   - Unit test `Kos` (parsing JSON, status `Penuh`) lulus, `flutter analyze` bersih, dan `flutter test` lulus.

---

### T03 — `KosListProvider` & Layar Daftar Kos Publik (`KosListScreen`)
1. **ID & Nama Task:** `T03` — `KosListProvider` & Layar Daftar Kos Publik (`KosListScreen`)
2. **User Story / AC Terkait:** `US01-AC1`, `US01-AC2`, `US01-AC3`
3. **File yang Dibuat/Diubah:**
   - `lib/providers/kos_list_provider.dart` *(baru)*
   - `lib/screens/kos_list_screen.dart` *(baru)*
   - `lib/main.dart` *(diubah: registrasi `KosListProvider` & beranda `KosListScreen`)*
   - `test/screens/kos_list_screen_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - Halaman utama dapat diakses tanpa login dan menampilkan daftar kos teks/ikon urut terbaru: nama, area/alamat, harga bulanan, jenis kos, sisa kamar atau label `Penuh` saat `sisaKamar == 0`.
   - Keadaan database kosong menampilkan pesan kosong tanpa error.
   - Kegagalan jaringan/Supabase tidak menyebabkan *crash* dan menampilkan pesan gagal koneksi + tombol coba lagi.
   - Widget test skenario data tampil (`Penuh`), kosong, dan gagal koneksi lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

### T04 — Layar Detail Kos (`KosDetailScreen`) dan Layar About (`AboutScreen`)
1. **ID & Nama Task:** `T04` — Layar Detail Kos (`KosDetailScreen`) dan Layar About (`AboutScreen`)
2. **User Story / AC Terkait:** `US03-AC1`, `US03-AC2`, `US03-AC3`, ketentuan `AGENTS.md` §7
3. **File yang Dibuat/Diubah:**
   - `lib/screens/kos_detail_screen.dart` *(baru)*
   - `lib/screens/about_screen.dart` *(baru)*
   - `lib/screens/kos_list_screen.dart` *(diubah: navigasi ketuk item → `KosDetailScreen` & menu About → `AboutScreen`)*
   - `test/screens/kos_detail_and_about_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - `KosDetailScreen` memuat detail kos terbaru dan menampilkan nama, area/alamat, harga bulanan, jenis, sisa kamar (atau `Penuh`), fasilitas, catatan opsional (jika ada), serta teks nomor HP/WA pemilik tanpa tautan WhatsApp eksternal.
   - Menangani kos yang baru dihapus (tampil pesan tidak ditemukan) dan gagal koneksi (tampil pesan error + tombol muat ulang).
   - `AboutScreen` menampilkan info singkat aplikasi dan identitas wajib `2415051096 - MADE PASEK MERTA SUJATI`.
   - Widget test `KosDetailScreen` dan `AboutScreen` lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

## Slice 2 — Pencarian Area/Alamat dan Filter Multi-Kriteria

### T05 — Kueri Pencarian & Filter di `KosRepository` dan `KosListProvider`
1. **ID & Nama Task:** `T05` — Kueri Pencarian & Filter di `KosRepository` dan `KosListProvider`
2. **User Story / AC Terkait:** `US02-AC1`, `US02-AC2`, `US02-AC3`
3. **File yang Dibuat/Diubah:**
   - `lib/repositories/kos_repository.dart` *(diubah)*
   - `lib/providers/kos_list_provider.dart` *(diubah)*
   - `test/providers/kos_list_provider_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - `KosRepository` dan `KosListProvider` mendukung pencarian `area_alamat` secara *case-insensitive*, filter `harga_bulanan <= maxHarga`, filter `jenis_kos` (`Putra`/`Putri`/`Campur`), serta multi-fasilitas dengan logika **AND** (memiliki semua fasilitas terpilih).
   - Saat koneksi terputus ketika kueri dikirim, pesan gagal koneksi tampil dan state input/filter pengguna tidak direset.
   - Unit test `KosListProvider` (parameter filter, hasil kosong, gagal koneksi menjaga filter) lulus; `flutter analyze` bersih; `flutter test` lulus.

---

### T06 — UI Pencarian & Filter pada `KosListScreen`
1. **ID & Nama Task:** `T06` — UI Pencarian & Filter pada `KosListScreen`
2. **User Story / AC Terkait:** `US02-AC1`, `US02-AC2`, `US02-AC3`
3. **File yang Dibuat/Diubah:**
   - `lib/screens/kos_list_screen.dart` *(diubah)*
   - `test/screens/kos_list_filter_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - `KosListScreen` menyediakan kolom cari area, input harga maksimal (`maks Rp...`), pilihan jenis kos (`Putra`/`Putri`/`Campur`), dan pilihan 4 fasilitas (`Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`) beserta aksi terapkan/reset.
   - Menampilkan pesan hasil kosong saat tidak ada kos yang cocok dan pesan gagal koneksi tanpa mereset input/filter saat jaringan error.
   - Widget test skenario cari/filter, hasil kosong, dan error menjaga filter lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

## Slice 3 — Autentikasi Pemilik dan Manajemen Kos Milik Sendiri

### T07 — `AuthRepository`, `AuthProvider`, dan Layar Autentikasi (`OwnerAuthScreen`)
1. **ID & Nama Task:** `T07` — `AuthRepository`, `AuthProvider`, dan Layar Autentikasi (`OwnerAuthScreen`)
2. **User Story / AC Terkait:** `US04-AC1`, `US04-AC2`, `US04-AC3`
3. **File yang Dibuat/Diubah:**
   - `lib/repositories/auth_repository.dart` *(baru)*
   - `lib/providers/auth_provider.dart` *(baru)*
   - `lib/screens/owner_auth_screen.dart` *(baru)*
   - `lib/screens/kos_list_screen.dart` *(diubah: tombol Kelola Kos)*
   - `lib/main.dart` *(diubah: registrasi `AuthProvider`)*
   - `test/screens/owner_auth_screen_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - Tombol Kelola Kos di `KosListScreen` membuka `OwnerAuthScreen` jika belum login.
   - Form Email & Kata Sandi (validasi min. 6 karakter) mendukung aksi **Daftar** dan **Masuk** via Supabase Auth tanpa wajib verifikasi email.
   - Kredensial tidak valid memunculkan pesan error validasi/autentikasi; koneksi terputus memunculkan pesan gagal koneksi dan tidak membuat sesi.
   - Widget test validasi, daftar/masuk sukses, dan gagal koneksi lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

### T08 — `OwnerKosProvider`, Layar Daftar Kos Milik Saya (`OwnerKosListScreen`), dan Logout
1. **ID & Nama Task:** `T08` — `OwnerKosProvider`, Layar Daftar Kos Milik Saya (`OwnerKosListScreen`), dan Logout
2. **User Story / AC Terkait:** `US04-AC1`, `US04-AC2`, `US04-AC4`
3. **File yang Dibuat/Diubah:**
   - `lib/repositories/kos_repository.dart` *(diubah: ambil kos berdasarkan `owner_id`)*
   - `lib/providers/owner_kos_provider.dart` *(baru)*
   - `lib/screens/owner_kos_list_screen.dart` *(baru)*
   - `lib/screens/owner_auth_screen.dart` *(diubah: arahkan ke `OwnerKosListScreen` saat sukses)*
   - `lib/screens/kos_list_screen.dart` *(diubah: langsung ke `OwnerKosListScreen` jika sudah login)*
   - `lib/main.dart` *(diubah: registrasi `OwnerKosProvider`)*
   - `test/screens/owner_kos_list_screen_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - `OwnerKosListScreen` menampilkan daftar kos milik pemilik yang sedang login (termasuk label `Penuh` bila `sisaKamar == 0`), keadaan kosong untuk pemilik baru, dan error + coba lagi saat gagal koneksi.
   - Tombol **Logout** menghapus sesi Supabase Auth dan mengembalikan pengguna keluar dari area pengelolaan ke `KosListScreen`.
   - Widget test daftar kos pemilik, keadaan kosong, dan *Logout* lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

### T09 — Tambah Kos Milik Sendiri (`KosFormScreen` Mode Tambah)
1. **ID & Nama Task:** `T09` — Tambah Kos Milik Sendiri (`KosFormScreen` Mode Tambah)
2. **User Story / AC Terkait:** `US05-AC1`, `US05-AC2`, `US05-AC3`
3. **File yang Dibuat/Diubah:**
   - `lib/repositories/kos_repository.dart` *(diubah: `insertKos`)*
   - `lib/providers/owner_kos_provider.dart` *(diubah: tambah kos & refresh)*
   - `lib/screens/kos_form_screen.dart` *(baru)*
   - `lib/screens/owner_kos_list_screen.dart` *(diubah: tombol Tambah Kos → `KosFormScreen`)*
   - `test/screens/kos_form_create_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - Form Tambah Kos memvalidasi seluruh kolom wajib (`nama`, `area_alamat`, `harga_bulanan > 0`, `jenis_kos`, `sisa_kamar >= 0`, `nomor_hp_wa` tidak kosong format bebas) serta pilihan 4 fasilitas dan `catatan` opsional.
   - Data tersimpan ke Supabase dengan `owner_id` pemilik login dan langsung memperbarui daftar pemilik maupun publik.
   - Input tidak valid ditolak dengan pesan validasi; gagal koneksi menampilkan pesan error dan menjaga isian form tetap utuh.
   - Widget test validasi, simpan sukses, dan gagal koneksi lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

### T10 — Ubah & Hapus Kos Milik Sendiri (`KosFormScreen` Mode Ubah & Konfirmasi Hapus)
1. **ID & Nama Task:** `T10` — Ubah & Hapus Kos Milik Sendiri (`KosFormScreen` Mode Ubah & Konfirmasi Hapus)
2. **User Story / AC Terkait:** `US06-AC1`, `US06-AC2`, `US06-AC3`, `US06-AC4`
3. **File yang Dibuat/Diubah:**
   - `lib/repositories/kos_repository.dart` *(diubah: `updateKos` & `deleteKos`)*
   - `lib/providers/owner_kos_provider.dart` *(diubah: ubah & hapus kos)*
   - `lib/screens/kos_form_screen.dart` *(diubah: mode ubah dengan prefill data)*
   - `lib/screens/owner_kos_list_screen.dart` *(diubah: aksi Ubah & Hapus dengan dialog konfirmasi)*
   - `test/screens/kos_edit_delete_test.dart` *(baru)*
4. **Kriteria Selesai:**
   - Mode Ubah memuat data lama, memvalidasi kolom wajib, dan memperbarui data di Supabase (termasuk ubah `sisa_kamar` menjadi `0` agar label `Penuh` tampil di publik).
   - Aksi Hapus menampilkan dialog konfirmasi; menyetujui melakukan *hard delete* di Supabase dan menghapus item dari daftar, membatalkan tidak mengubah data.
   - Gagal koneksi saat ubah/hapus menampilkan pesan error dan tidak mengubah data.
   - Kebijakan RLS di Supabase diverifikasi menolak `UPDATE`/`DELETE` lintas pemilik (`US06-AC3`).
   - Widget test ubah, konfirmasi/batal hapus, dan error koneksi lulus; `flutter analyze` bersih; `flutter test` lulus; diverifikasi di device/emulator.

---

## Penutup — Pengujian Tambahan & Verifikasi Akhir

### T11 — Unit/Widget Test Tambahan dan Verifikasi Akhir Seluruh Acceptance Criteria
1. **ID & Nama Task:** `T11` — Unit/Widget Test Tambahan dan Verifikasi Akhir Seluruh Acceptance Criteria
2. **User Story / AC Terkait:** Seluruh `US01`–`US06` (`US01-AC1` s.d. `US06-AC4`) & NFR `PRD.md`
3. **File yang Dibuat/Diubah:**
   - `test/models/kos_test.dart` *(dilengkapi bila ada edge case)*
   - `test/providers/kos_list_provider_test.dart` *(dilengkapi)*
   - `test/providers/auth_provider_test.dart` *(baru)*
   - `test/providers/owner_kos_provider_test.dart` *(baru)*
   - `test/screens/*` *(melengkapi skenario tepi yang belum tercakup)*
4. **Kriteria Selesai:**
   - Seluruh unit test dan widget test mencakup skenario normal, kosong, validasi batas, dan gagal koneksi tanpa *skip*.
   - `flutter analyze` bersih tanpa warning/error dan `flutter test` lulus 100%.
   - Verifikasi manual *end-to-end* di emulator/device Android terhadap seluruh AC (`US01`–`US06`), uji keamanan RLS lintas pemilik, dan pengecekan tidak ada kredensial/key di repositori.
   - Melaporkan hasil verifikasi secara jujur termasuk bagian mana pun yang tidak dapat dijalankan (jika ada).

