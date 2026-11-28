# AGENTS.md — Aturan Kerja Agen AI (KosFinder)

## 1. Konteks Proyek & Dokumen Acuan
- **Proyek:** KosFinder — aplikasi Android pencarian dan pengelolaan kos di sekitar kampus (Versi 1).
- **Dokumen acuan utama** (wajib dibaca dan dipatuhi sebelum mengerjakan task):
  - `docs/PRD.md` — kebutuhan produk, scope v1, user stories, dan acceptance criteria.
  - `docs/ARCHITECTURE.md` — arsitektur aplikasi, struktur folder, skema database, dan kebijakan RLS.
  - `docs/TASKS.md` — daftar task terurut, ID task, dan cakupan masing-masing task.

## 2. Cara Kerja
- Kerjakan **satu task per permintaan**.
- **Jangan mengubah file di luar cakupan task** yang sedang dikerjakan.
- **Rencanakan terlebih dahulu** dan minta konfirmasi sebelum melakukan perubahan besar.
- **Pilih solusi paling sederhana** yang memenuhi kebutuhan tanpa *over-engineering*.
- **Jangan menambah package baru** (di `pubspec.yaml` atau platform lain) tanpa persetujuan eksplisit pengguna.

## 3. Teknologi
- **Framework UI:** Flutter (Android)
- **State Management:** Provider
- **Backend & Auth:** Supabase (PostgreSQL, Row Level Security, Supabase Auth)

## 4. Keamanan
- **Tidak ada key atau password di kode:** Jangan pernah menaruh API key, kredensial, token, atau password secara *hardcoded* di dalam kode sumber maupun repositori.
- **`service_role` key dilarang di aplikasi:** Aplikasi Flutter hanya boleh memakai `anon` key publik; `service_role` key tidak pernah dimasukkan atau digunakan di kode klien.
- **Hak akses di sisi database:** Semua aturan akses data ditegakkan dengan **Row Level Security (RLS)** di Supabase (bukan hanya validasi di UI/klien).

## 5. Aturan Git
- **Satu task satu commit.**
- Pesan commit **wajib menyebut ID task** (contoh: `feat(T01): ...` atau `T01 - ...`).

## 6. Definition of Done (DoD)
Sebuah task dianggap selesai hanya jika seluruh syarat berikut terpenuhi:
1. `flutter analyze` bersih (tanpa error maupun warning yang belum diselesaikan).
2. `flutter test` lulus seluruhnya.
3. Aplikasi dijalankan dan diverifikasi di device/emulator.
4. Agen melaporkan secara jujur dan jelas apa saja yang **belum diuji**.

## 7. Identitas Halaman About
- Halaman **About** di aplikasi wajib menampilkan NIM dan Nama berikut:
  `2415051096 - MADE PASEK MERTA SUJATI`

