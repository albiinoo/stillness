# UX Audit & Redesign Seamlessness: Stillness (Android Seamlessness)

| Metadata | Detail |
| :--- | :--- |
| **Aplikasi** | Stillness (Mobile Flutter — Android & iOS) |
| **Versi Audit** | 2.0 (Android Seamlessness Redesign) |
| **Tanggal** | 30 Desember 2026 |
| **Referensi Panduan** | [Android Developers — Design for Seamlessness](https://developer.android.com/guide/practices/app-design/seamlessness?hl=id) |
| **File Figma** | [Stillness — Mobile UI/UX Design System & MVP](https://www.figma.com/design/e686h6eEFJmrcOey5ecRRc) *(Halaman `02 — Components Library` & `04 — Seamlessness Audit & Redesign`)* |
| **Dokumen Terkait** | [PRD](./PRD.md) · [SRS](./SRS.md) · [SDD](./SDD.md) · [UI/UX Spec](./UI_UX_SPEC.md) |

---

## 1. Audit Temuan & Perbaikan Prioritas

Hasil audit langsung pada 13 layar v1.0 di Figma menemukan **7 celah utama** (termasuk **12 elemen interaktif terukur < 48dp**) beserta perbaikannya:

| Prioritas | Area Temuan | Masalah UX Saat Ini (v1.0) | Solusi Android Seamlessness (v2.0) |
| :---: | :--- | :--- | :--- |
| **P0** | **Ergonomi Touch Target < 48dp** | 12 elemen interaktif < 48dp: `Crisis Quick Access` (36dp), `Icon/More` (18dp), `EmpathyChip` (44dp), `Visibility Toggle` (46dp), dan filter pill (~28dp). | Tambah token `space/touch-min = 48`; buat `IconAction48` (48×48dp), naikkan `EmpathyChip` ke 48dp, `Visibility Toggle` ke 52dp, dan letakkan CTA utama di zona jempol bawah. |
| **P0** | **Friksi Onboarding 3 Langkah** | Pengguna harus melewati 3 layar terpisah + *checkbox blocking* + pilih 6 topik sebelum menyentuh refleksi pertama. | Gabungkan menjadi **1-Step Zero-Friction Onboarding**: identitas anonim & avatar langsung siap pakai (`IconAction48 Refresh`), *Content Warning* ringkas dapat diperluas (*optional detail*), 1 CTA *"Mulai Refleksi Sekarang"*. |
| **P0** | **State Preservation & Continuity** | Belum ada indikator *auto-draft* (`onPause()`/`onSaveInstanceState()`) maupun *offline queue* & *inline retry* tanpa reset teks. | Tambah komponen **`AutoDraftBar`** (*Auto-Saved*, *Offline Queued*, *Inline Retry*) serta **Sticky 56dp Toolbar** di atas *soft keyboard* pada layar sempit 360dp. |
| **P0** | **Modal Blocking Memutus Konteks** | Modal krisis terpusat memblokir penuh layar; konfirmasi simpan/pemulihan rawan memutus orientasi pengguna. | Ganti ke **Contextual Crisis Bottom Sheet** (draf & konteks layar di belakang tetap terjaga) + **`GentleSnackbar`** non-intrusif (*Saved*, *Undo Reaction*, *Garden Recovery*, *Offline Queue*). |
| **P1** | **Scannability & Undo di Wall** | Ikon More 18dp rawan salah ketuk; tidak ada umpan balik *Undo* singkat saat mengetuk reaksi empati atau report. | Perluas *whitespace* kartu Wall, gunakan `IconAction48 (More)` → `ReportModal` bottom sheet, + **`GentleSnackbar`** *"Peluk virtual terkirim secara anonim · Urungkan"*. |
| **P1** | **Kelengkapan State Komponen** | `Button` hanya memiliki `Default` & `Disabled`; belum ada `Pressed`, `Loading`, `Error`, dan `Offline`. | Tambahkan **`Button / Seamless States`** (6 state penuh, 48dp) di `02 — Components Library`. |
| **P1** | **Adaptive Layout & Orientasi** | Baru tersedia 1 ukuran `390×844`; belum mengakomodasi layar sempit `360dp` saat keyboard terbuka & Tablet/Foldable. | Tambahkan specimen **`360×740` Compact + Keyboard Open** dan **`880×740` Tablet/Foldable Two-Pane + 84dp Navigation Rail** (lebar baca teks ≤ 65 karakter). |

---

## 2. Ringkasan Revisi Design System (Halaman `02 — Components Library`)

1. **Token Baru:** `space/touch-min = 48` (Collection `Spacing & Radius`, scope `WIDTH_HEIGHT`).
2. **Komponen Diperbarui:** Seluruh 6 varian `EmpathyChip` dinaikkan tingginya dari `44pt` → **`48dp`**.
3. **Komponen Baru:**
   - `Button / Seamless States`: `Default`, `Pressed`, `Disabled`, `Loading` (spinner SVG), `Error` (*Inline Retry*), `Offline` (*Simpan ke Antrean Offline*).
   - `IconAction48`: `Crisis`, `Profile`, `More`, `Refresh` (semua persis `48 × 48 dp`).
   - `AutoDraftBar`: `Auto-Saved`, `Offline Queued`, `Inline Retry`.
   - `GentleSnackbar`: `Saved`, `Undo Reaction`, `Garden Recovery`, `Offline Queue`.

---

## 3. Spesifikasi Perbandingan Layar (Sebelum vs Sesudah — Halaman `04`)

1. **Onboarding:** 3 layar beruntun + checkbox blocking → **1-Step Zero-Friction** (alias & avatar langsung aktif, 48dp tombol acak, *Content Warning* ringkas opsional diperluas, CTA di *thumb zone*).
2. **Daily Prompt:** Tanpa status draf & ikon 36dp → **Seamless Daily Prompt** (`IconAction48`, `AutoDraftBar`, *52dp Private/Wall toggle*, thumb-zone CTA, `GentleSnackbar` simpan, serta mode `360dp` dengan *sticky toolbar* di atas keyboard).
3. **Wall of Empathy:** Chip 44dp & ikon More 18dp → **Scannable Wall** (filter 48dp, `IconAction48 (More)` → `ReportModal` bottom sheet, `EmpathyChip` 48dp + `GentleSnackbar` *Urungkan*).
4. **Mindfulness Garden:** State layu/segar statis → **Non-Blaming Recovery** (`GentleSnackbar` *"Tanamanmu segar kembali · 6 hari bertumbuh"*, tanpa pop-up menyalahkan atau modal blocking).
5. **Journal & Crisis Support:** Filter kecil & modal krisis blocking → **48dp Quick Filters + Supportive Empty State** + **Contextual Crisis Bottom Sheet** (*offline-ready*, menjaga draf tetap aman di layar belakang).
6. **Adaptive Layout:** `360dp` Compact (Keyboard-Open) + `880×740` Tablet/Foldable Two-Pane (`Navigation Rail 84dp` + Daily Prompt di kiri + Mindfulness Garden di kanan).

---

## 4. Prototype, Micro-Interaction & Edge Cases

| Aspek | Spesifikasi Implementasi (Flutter / Android) |
| :--- | :--- |
| **PromptCard → Editor** | Shared *Container Transform*, `300 ms`, `cubic-bezier(0.2, 0, 0, 1)` (M3 Emphasized Decelerate). |
| **Bottom Sheet (`Report` & `Crisis`)** | Slide-up `280 ms` (in) / `220 ms` (out) + scrim fade `180 ms`; mendukung *swipe down* untuk tutup mulus. |
| **Tab Switch (Bottom Nav / Rail)** | Cross-fade `200 ms`; mempertahankan posisi *scroll* tiap tab (`PageStorageKey`). |
| **Garden Recovery (`Wilted → Healthy`)** | Bloom & water ripple `450 ms` `ease-out` stabil 60 fps. |
| **Predictive Back / Swipe Back** | Saat mengetik, **jangan** munculkan dialog *"Buang perubahan?"* — langsung *auto-save* ke `pending_draft` + `GentleSnackbar` *"Draf tersimpan sementara"*. |
| **EmpathyChip & Report Undo** | *Optimistic UI* `< 50 ms` + light haptic + `GentleSnackbar` *"Urungkan"* (`3,5 dtk` reaksi / `4 dtk` report). |
| **Teks Panjang (400 char) & Keyboard** | Scroll internal di `TextArea`; counter `≥ 380/400` berubah lembut ke *Warm Clay* (bukan merah menyala); toolbar Privat & Simpan tetap *sticky* di atas keyboard. |
| **Offline, Timeout & Rotasi (`onPause`)** | Simpan teks/mood/visibility di `ViewModel`/Riverpod + `Hive`; kirim dengan `Idempotency-Key` dan *exponential backoff* saat online (hemat baterai). |
