# Rencana Pengujian KosFinder Versi 1

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
|---|---|---|---|---|---|
| TP-US01-AC1 | US01-AC1 | Buka halaman utama saat belum masuk dan pastikan terdapat beberapa kos, termasuk kos dengan sisa kamar 0. Periksa urutan, harga, area, jenis, dan status ketersediaan. | Daftar kos tampil tanpa login, berurutan berdasarkan waktu dibuat terbaru, memuat harga bulanan, area, jenis kos, serta memberi label `Penuh` pada kos bersisa 0. |  |  |
| TP-US01-AC2 | US01-AC2 | Kosongkan data kos pada database, lalu buka halaman daftar kos tanpa masuk. | Tampil pesan keadaan kosong yang jelas; aplikasi tidak menampilkan error. |  |  |
| TP-US01-AC3 | US01-AC3 | Matikan koneksi perangkat atau blokir respons Supabase, lalu buka halaman daftar kos. | Aplikasi tidak crash dan menampilkan pesan gagal koneksi beserta opsi coba lagi. |  |  |
| TP-US02-AC1 | US02-AC1 | Masukkan area dalam kapital maupun huruf kecil, atur harga maksimal, pilih jenis kos, lalu pilih beberapa fasilitas tetap. | Hasil pencarian case-insensitive, harga tidak melebihi batas maksimal, jenis sesuai pilihan, dan hanya kos yang memiliki seluruh fasilitas terpilih (AND) yang tampil. |  |  |
| TP-US02-AC2 | US02-AC2 | Jalankan pencarian atau filter yang dipastikan tidak memiliki kos yang cocok. | Tampil pesan bahwa tidak ada hasil tanpa menampilkan kos yang tidak cocok. |  |  |
| TP-US02-AC3 | US02-AC3 | Atur koneksi pencarian/filter, pilih beberapa filter dan isi area, lalu putuskan koneksi saat kueri dikirim. | Tampil pesan gagal koneksi dan seluruh input area serta pilihan filter tetap terjaga tanpa reset. |  |  |
| TP-US03-AC1 | US03-AC1 | Pilih satu kos dari daftar lalu buka halaman detail. | Detail menampilkan nama, area/alamat, harga bulanan, jenis, sisa kamar atau `Penuh`, fasilitas, catatan jika ada, dan teks nomor HP/WA pemilik tanpa tautan WhatsApp eksternal. |  |  |
| TP-US03-AC2 | US03-AC2 | Pastikan seorang pemilik menghapus kos, lalu coba buka detail kos tersebut dari tautan atau halaman pencarian yang masih terbuka. | Aplikasi menampilkan pesan data kos tidak ditemukan atau keadaan kosong. |  |  |
| TP-US03-AC3 | US03-AC3 | Putuskan koneksi saat membuka halaman detail kos. | Tampil pesan gagal koneksi beserta opsi muat ulang. |  |  |
| TP-US04-AC1 | US04-AC1 | Di layar autentikasi, masukkan Email valid dan Kata Sandi minimal 6 karakter, lalu pilih Daftar atau Masuk. | Supabase Auth membuat sesi dan aplikasi mengarahkan ke daftar kos milik pemilik; verifikasi email tidak diwajibkan. |  |  |
| TP-US04-AC2A | US04-AC2 | Coba Daftar/Masuk dengan Kata Sandi kurang dari 6 karakter atau kredensial salah. | Sistem menampilkan error validasi atau autentikasi; kredensial tidak diterima. |  |  |
| TP-US04-AC2B | US04-AC2 | Masuk sebagai pemilik baru yang belum memiliki data kos. | Daftar kos miliknya menampilkan keadaan kosong. |  |  |
| TP-US04-AC3 | US04-AC3 | Isi form Daftar/Masuk lalu putuskan koneksi sebelum menekan tombol atau saat permintaan dikirim. | Tampil pesan gagal koneksi dan tidak ada sesi autentikasi yang dibuat. |  |  |
| TP-US04-AC4 | US04-AC4 | Masuk sebagai pemilik, buka halaman kelola kos, lalu tekan tombol Logout. | Sesi Supabase Auth dihapus dan pemilik keluar dari area pengelolaan kos. |  |  |
| TP-US05-AC1 | US05-AC1 | Masuk sebagai pemilik, isi nama kos, area/alamat, harga bulanan positif, jenis kos, sisa kamar tidak negatif, dan nomor HP/WA tidak kosong; tambahkan catatan/fasilitas bila perlu, lalu tekan Simpan. | Data tersimpan dengan `owner_id` pemilik yang masuk dan langsung tampil pada daftar publik. |  |  |
| TP-US05-AC2A | US05-AC2 | Kosongkan satu atau lebih kolom wajib seperti nama kos, area/alamat, atau HP/WA, lalu tekan Simpan. | Sistem menolak penyimpanan dan menampilkan pesan validasi pada kolom yang tidak valid. |  |  |
| TP-US05-AC2B | US05-AC2 | Masukkan harga 0 atau negatif dan/atau sisa kamar negatif pada form, lalu tekan Simpan. | Sistem menolak penyimpanan dan menampilkan pesan validasi bahwa harga harus lebih dari 0 dan sisa kamar tidak boleh negatif. |  |  |
| TP-US05-AC3 | US05-AC3 | Isi form tambah kos dengan data valid, lalu putuskan koneksi saat menekan Simpan. | Tampil pesan gagal koneksi dan seluruh isian form tetap terjaga. |  |  |
| TP-US06-AC1 | US06-AC1 | Masuk sebagai pemilik kos, ubah sisa kamar menjadi nilai tidak negatif atau ubah harga menjadi nilai positif, lengkapi semua kolom wajib, lalu tekan Simpan. | Supabase memperbarui kos milik pemilik dan perubahan, termasuk label `Penuh` saat sisa kamar 0, langsung tampil pada publik. |  |  |
| TP-US06-AC2A | US06-AC2 | Pilih kos milik sendiri, tekan Hapus, lalu setujui dialog konfirmasi. | Kos dihapus permanen dari Supabase dan hilang dari daftar publik. |  |  |
| TP-US06-AC2B | US06-AC2 | Pilih kos milik sendiri, tekan Hapus, lalu batalkan dialog konfirmasi. | Data kos tetap ada dan tidak berubah. |  |  |
| TP-US06-AC3 | US06-AC3 | Autentikasi sebagai Pemilik A, lalu coba kirim permintaan `UPDATE` atau `DELETE` langsung ke kos milik Pemilik B melalui endpoint Supabase. | RLS menolak permintaan dan data kos milik Pemilik B tidak berubah. |  |  |
| TP-US06-AC4A | US06-AC4 | Ubah kos milik sendiri dengan data valid, lalu putuskan koneksi saat permintaan Simpan dikirim. | Tampil pesan gagal koneksi dan data kos tidak berubah. |  |  |
| TP-US06-AC4B | US06-AC4 | Setujui konfirmasi hapus kos milik sendiri, lalu putuskan koneksi saat permintaan hapus dikirim. | Tampil pesan gagal koneksi dan data kos tidak berubah. |  |  |
