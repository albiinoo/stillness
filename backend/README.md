# Stillness Backend REST API (Modular Monolith)

REST API untuk aplikasi mobile **Stillness** sesuai kontrak [docs/SDD.md](../docs/SDD.md) dan [docs/SRS.md](../docs/SRS.md).

## Tech Stack
- **Runtime:** Node.js `>=22.13` (memakai `node:sqlite` bawaan untuk zero-config dev/testing; skema produksi PostgreSQL siap pakai di `src/db/schema.postgres.sql`)
- **Framework:** Express 5 + Helmet + CORS
- **Auth:** Zero-PII Anonymous JWT (`access_token` + `refresh_token`)
- **Testing:** `node:test` + `node:assert/strict` (integrasi penuh in-memory SQLite)

## Cara Menjalankan Lokal
```bash
cd backend
cp .env.example .env
npm install
npm run dev
```

Jalankan pengujian integrasi:
```bash
npm test
```

## Ringkasan Endpoint (`/api/v1`)
| Method | Path | Auth | Keterangan |
| :--- | :--- | :--- | :--- |
| `GET` | `/health` | Publik | Status server & jumlah prompt aktif (30) |
| `POST` | `/api/v1/auth/anonymous` | Publik | Registrasi akun anonim (Zero-PII) + inisialisasi taman |
| `POST` | `/api/v1/auth/refresh` | Publik | Perbarui JWT `access_token` |
| `GET` | `/api/v1/prompts/today?local_date=YYYY-MM-DD` | Bearer | Ambil Daily Prompt (rotasi deterministik 30 hari) |
| `POST` | `/api/v1/reflections` | Bearer | Simpan refleksi (`private` / `public_anonymous`) + `Idempotency-Key` + moderasi + update taman atomik |
| `GET` | `/api/v1/reflections/me` | Bearer | Riwayat jurnal milik pengguna (terisolasi per `user_id`) |
| `PATCH` | `/api/v1/reflections/:id/visibility` | Bearer | Ubah privasi refleksi (cek moderasi & rate limit jika ke publik) |
| `DELETE` | `/api/v1/reflections/:id` | Bearer | Hapus refleksi tanpa menghukum progres taman |
| `GET` | `/api/v1/wall?topic=...` | Bearer | Feed Wall of Empathy anonim (tanpa `user_id`, mengecualikan pos yg dilaporkan) |
| `PUT` / `DELETE` | `/api/v1/wall/:id/reactions/:type` | Bearer | Tambah/batal reaksi empati terarah (`relate`, `cheer`, `hug`) |
| `POST` | `/api/v1/wall/:id/reports` | Bearer | Laporkan konten; otomatis `hidden_under_review` saat `>= 3` pelapor unik |
| `GET` | `/api/v1/garden/me?local_date=YYYY-MM-DD` | Bearer | Evaluasi Mindfulness Garden & Gentle Streak (absen `>= 2` hari = `wilted`, tanpa reset) |
| `GET` | `/api/v1/crisis-resources` | Publik | Disclaimer non-medis & daftar layanan bantuan krisis |

## Migrasi ke PostgreSQL (Produksi)
Gunakan `src/db/schema.postgres.sql` untuk menyiapkan 7 tabel identik di PostgreSQL/Supabase.
