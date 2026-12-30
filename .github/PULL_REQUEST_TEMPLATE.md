## Ringkasan Perubahan
<!-- Jelaskan singkat apa yang dikerjakan pada PR ini dan alasannya -->

## Referensi Tugas / Kebutuhan
- **PRD User Story:** <!-- mis. US 2.1 -->
- **SRS Requirement:** <!-- mis. FR-04, FR-05, NFR-06 -->
- **Layar Figma:** <!-- mis. 01 — Daily Prompt, 05 — Keyboard Open -->

## Tipe Perubahan
- [ ] `feat`: Fitur baru
- [ ] `fix`: Perbaikan bug
- [ ] `refactor`: Perbaikan struktur kode tanpa mengubah perilaku
- [ ] `docs`: Pembaruan dokumentasi (`PRD`, `SRS`, `SDD`, `UI_UX_SPEC`, `README`)
- [ ] `test`: Penambahan / perbaikan unit atau widget test
- [ ] `chore`: Konfigurasi build, dependensi, atau tooling

## Bukti Visual / Screenshot (Wajib untuk Perubahan UI)
<!-- Tempel screenshot Before / After (Portrait 360–390dp, serta Keyboard Open / Offline State bila relevan) -->

| Sebelum | Sesudah |
| :---: | :---: |
| *(opsional)* | *(tempel screenshot di sini)* |

## Checklist Kualitas, Privasi & Seamlessness (Stillness)
- [ ] Tidak ada data pribadi (**Zero-PII**: nama asli, email, no HP, lokasi presisi) yang dikumpulkan atau masuk ke log.
- [ ] Entri `visibility = private` terisolasi ketat dan tidak bocor ke feed publik.
- [ ] Menggunakan token warna **Calm Blue** (`#F6F8FA`, `#EDF2F6`, `#1E2E3E`, tanpa warna merah menyala untuk notifikasi biasa).
- [ ] Seluruh elemen interaktif memenuhi **touch target minimal 48dp**.
- [ ] Sudah menangani state **Loading/Skeleton**, **Empty State**, dan **Error/Offline** (draf tidak ter-reset saat koneksi putus).
- [ ] `flutter analyze` bebas error/warning baru dan `flutter test` lulus.
- [ ] Tidak ada file `.env`, keystore, atau credential yang ikut ter-commit.

## Catatan untuk Reviewer
<!-- Hal spesifik yang perlu dicek reviewer atau cara mengetes fitur ini secara manual -->
