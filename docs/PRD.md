# PRD: KosFinder (Versi 1)

**Platform:** Android (Flutter) | **Backend:** Supabase (PostgreSQL, RLS, Auth)

## 1. Masalah dan Tujuan yang Bisa Diukur

- **Masalah:** Info kos tersebar di media sosial, grup WhatsApp, dan mulut ke mulut. Pencari sulit membandingkan harga dan fasilitas; pemilik kesulitan memperbarui ketersediaan kamar.
- **Tujuan Terukur:**
  1. Pencari dapat melihat daftar, mencari area, menyaring (harga, jenis, fasilitas), dan melihat detail beserta kontak pemilik tanpa login dalam ≤ 3 langkah.
  2. Pemilik dapat mendaftar, memublikasikan kos, dan memperbarui sisa kamar secara mandiri dalam ≤ 2 menit, dengan 100% perubahan langsung tampil ke pencari.
  3. 100% aksi tambah, ubah, dan hapus kos hanya berhasil untuk pemilik sah yang terautentikasi.

## 2. Pengguna

- **Pencari Kos:** Mahasiswa atau masyarakat yang mencari kos di sekitar kampus (akses publik tanpa login).
- **Pemilik Kos:** Pihak yang memublikasikan dan mengelola kos miliknya sendiri (wajib daftar/masuk via Email & Kata Sandi di Supabase Auth).

## 3. Scope Versi 1

- **Masuk (In-Scope):**
  - *Pencari:* Daftar kos teks dan ikon (urut terbaru; sisa kamar `0` berlabel `Penuh`), pencarian area/alamat (*case-insensitive*), filter harga maksimal (`maks Rp...`), jenis kos (`Putra`/`Putri`/`Campur`), dan 4 fasilitas tetap (`Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor` dengan logika AND), serta detail kos (catatan opsional dan teks nomor HP/WA pemilik).
  - *Pemilik:* Daftar, masuk, dan *Logout* (Email + Kata Sandi min. 6 karakter), lihat daftar kos sendiri, tambah/ubah kos sendiri (wajib: nama, area/alamat, harga bulanan > 0, jenis kos, sisa kamar ≥ 0, HP/WA tidak kosong format bebas; opsional: catatan bebas; pilihan dari 4 fasilitas tetap), dan hapus kos sendiri (*hard delete* dengan konfirmasi).
- **TIDAK Masuk (Out-of-Scope):**
  - Pembayaran *online*, *chat*, tombol/tautan buka WhatsApp eksternal, ulasan & *rating*, rekomendasi AI, verifikasi identitas pemilik, peran Admin/Moderator, fitur lapor, *upload*/tautan foto, peta, serta verifikasi email wajib / lupa kata sandi.

## 4. Non-Functional Requirements (NFR)

- **Keamanan:** Kebijakan RLS Supabase membatasi `INSERT`/`UPDATE`/`DELETE` tabel kos hanya jika `auth.uid() = owner_id`; permintaan ubah/hapus kos milik orang lain ditolak server.
- **Keandalan:** Kegagalan jaringan atau error Supabase pada setiap layar tidak menyebabkan *crash* dan menampilkan pesan error beserta opsi coba lagi.
- **Kemudahan Pakai:** Tampilan murni teks dan ikon menampilkan status `Penuh` saat sisa kamar `0`, serta dialog konfirmasi sebelum *hard delete*.
- **Performa:** Pemuatan daftar, pencarian area, dan filter dari Supabase selesai dalam ≤ 2 detik pada jaringan 4G (hingga 500 data kos).
- **Privasi:** Pencari tanpa login dan tanpa pengumpulan data pribadi; hanya nomor HP/WA kontak kos yang diinput pemilik yang tampil ke publik; kredensial tidak disimpan dalam teks biasa.

## 5. User Stories

- **US01:** Sebagai Pencari Kos, saya ingin melihat daftar kos beserta harga, jenis, sisa kamar, dan fasilitasnya tanpa login, agar dapat membandingkan pilihan kos dengan cepat.
- **US02:** Sebagai Pencari Kos, saya ingin mencari berdasarkan area/alamat serta menyaring harga, jenis kos, dan fasilitas tetap, agar cepat menemukan kos yang sesuai.
- **US03:** Sebagai Pencari Kos, saya ingin melihat detail lengkap kos beserta teks nomor HP/WA pemilik, agar dapat mengecek informasi dan menghubungi pemilik secara mandiri.
- **US04:** Sebagai Pemilik Kos, saya ingin mendaftar, masuk, dan keluar (*Logout*) dengan Email dan Kata Sandi, agar dapat mengelola daftar kos milik saya sendiri secara aman.
- **US05:** Sebagai Pemilik Kos, saya ingin menambah data kos beserta kontak HP/WA wajib dan sisa kamar, agar pencari dapat menemukan kos saya.
- **US06:** Sebagai Pemilik Kos, saya ingin mengubah (termasuk sisa kamar) dan menghapus kos milik saya sendiri, agar data kos di publik selalu akurat.

## 6. Acceptance Criteria

- **US01 (Daftar Kos)**
  - **US01-AC1:** *Given* ada data kos termasuk kos bersisa kamar `0`, *When* Pencari membuka halaman utama tanpa login, *Then* daftar kos teks/ikon tampil berurutan dari yang terbaru (berdasarkan waktu dibuat) dengan harga bulanan, area, jenis kos, dan label `Penuh` untuk sisa kamar `0`.
  - **US01-AC2:** *Given* database kos masih kosong, *When* Pencari membuka daftar kos, *Then* tampil pesan keadaan kosong tanpa error.
  - **US01-AC3:** *Given* perangkat luring atau Supabase gagal merespons, *When* daftar dimuat, *Then* aplikasi tidak *crash* dan menampilkan pesan gagal koneksi + coba lagi.
- **US02 (Cari & Filter Kos)**
  - **US02-AC1:** *Given* kos memiliki area, harga, jenis (`Putra`/`Putri`/`Campur`), dan fasilitas dari 4 opsi (`Wi-Fi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`), *When* Pencari mengetik area (kapital/kecil bebas), mengisi harga maksimal (`maks Rp...`), serta memilih jenis dan beberapa fasilitas, *Then* tampil hanya kos yang cocok *case-insensitive*, harga ≤ batas maksimal, sesuai jenis, dan memiliki **semua** fasilitas terpilih (logika AND).
  - **US02-AC2:** *Given* tidak ada kos yang sesuai kueri/filter, *When* pencarian dijalankan, *Then* tampil pesan hasil kosong.
  - **US02-AC3:** *Given* koneksi terputus saat mencari/memfilter, *When* kueri dikirim, *Then* tampil pesan gagal koneksi tanpa mereset input/filter pengguna.
- **US03 (Detail Kos)**
  - **US03-AC1:** *Given* Pencari memilih kos dari daftar, *When* halaman detail dibuka, *Then* tampil nama, area/alamat, harga bulanan, jenis, sisa kamar (atau `Penuh`), fasilitas, catatan opsional (jika ada), dan teks nomor HP/WA tanpa tautan WhatsApp eksternal.
  - **US03-AC2:** *Given* kos baru saja dihapus pemilik sebelum detail dibuka, *When* Pencari memuat detailnya, *Then* tampil pesan data kos tidak ditemukan/kosong.
  - **US03-AC3:** *Given* koneksi gagal saat memuat detail, *When* halaman dibuka, *Then* tampil pesan gagal koneksi dan opsi muat ulang.
- **US04 (Daftar, Masuk, & Logout Pemilik)**
  - **US04-AC1:** *Given* Pemilik berada di layar autentikasi, *When* mengisi Email valid dan Kata Sandi minimal 6 karakter lalu menekan Daftar/Masuk, *Then* Supabase Auth membuat sesi tanpa wajib verifikasi email dan mengarahkan ke daftar kos miliknya.
  - **US04-AC2:** *Given* kata sandi < 6 karakter / salah, atau pemilik baru belum memiliki kos, *When* proses selesai, *Then* kredensial tidak valid memunculkan error validasi/autentikasi, sedangkan pemilik baru melihat keadaan kosong di daftar kosnya.
  - **US04-AC3:** *Given* jaringan terputus saat mengirim form Daftar/Masuk, *When* tombol ditekan, *Then* tampil pesan gagal koneksi dan sesi tidak dibuat.
  - **US04-AC4:** *Given* Pemilik sedang masuk di halaman kelola kos, *When* menekan tombol *Logout*, *Then* sesi Supabase Auth dihapus dan Pemilik keluar dari area pengelolaan kos.
- **US05 (Tambah Kos)**
  - **US05-AC1:** *Given* Pemilik sudah masuk dan mengisi semua kolom wajib (nama kos, area/alamat, harga bulanan > 0, jenis kos, sisa kamar ≥ 0, nomor HP/WA tidak kosong format bebas) serta fasilitas/catatan opsional, *When* menekan Simpan, *Then* data tersimpan dengan `owner_id` miliknya dan tampil di publik.
  - **US05-AC2:** *Given* ada kolom wajib kosong (termasuk nama, area/alamat, atau HP/WA), harga ≤ 0, atau sisa kamar `< 0`, *When* menekan Simpan, *Then* sistem menolak simpan dan menampilkan pesan validasi.
  - **US05-AC3:** *Given* koneksi terputus saat menekan Simpan, *When* permintaan gagal, *Then* tampil pesan gagal koneksi dan isian form tetap terjaga.
- **US06 (Ubah & Hapus Kos)**
  - **US06-AC1:** *Given* Pemilik mengubah sisa kamar (≥ 0) atau harga (> 0) kos miliknya dengan semua kolom wajib terisi, *When* menekan Simpan, *Then* data di Supabase diperbarui dan publik melihat perubahan (termasuk label `Penuh` bila sisa kamar `0`).
  - **US06-AC2:** *Given* Pemilik memilih Hapus pada kos miliknya, *When* menyetujui dialog konfirmasi, *Then* data dihapus permanen (*hard delete*) dari Supabase dan hilang dari daftar; jika batal, data tetap ada.
  - **US06-AC3:** *Given* Pemilik A mengirim permintaan `UPDATE`/`DELETE` ke kos milik Pemilik B (mis. via endpoint Supabase langsung), *When* backend memprosesnya, *Then* RLS menolak aksi dan data Pemilik B tidak berubah.
  - **US06-AC4:** *Given* koneksi terputus saat menyimpan perubahan atau konfirmasi hapus, *When* permintaan gagal, *Then* tampil pesan gagal koneksi dan data tidak berubah.
