# Spesifikasi Desain UI/UX (Figma Design Spec): Stillness — Calm Blue

| Metadata | Detail |
| :--- | :--- |
| **Nama Produk** | Stillness — Refleksi Harian, Wall of Empathy & Mindfulness Garden |
| **Versi Dokumen** | 2.0 (Selaras **Stillness — Calm Blue UI/UX Design System & MVP** + Android Seamlessness) |
| **Tanggal** | 30 Desember 2026 |
| **File Figma Utama** | [Stillness — Calm Blue UI/UX (Design System & MVP)](https://www.figma.com/design/dNgZ6fzmnLwywBXeMavQhw) |
| **Dokumen Referensi** | [PRD](./PRD.md) · [SRS](./SRS.md) · [SDD](./SDD.md) · [Seamlessness Audit](./SEAMLESSNESS_AUDIT.md) |
| **Frame Referensi Figma** | Utama: **390 × 844 pt** · Uji Responsif: **360 × 740 dp** (Compact Android + Keyboard) & **880 × 740 dp** (Tablet/Foldable Two-Pane) |
| **Standar Aksesibilitas** | WCAG 2.1 Level AA (kontras teks ≥ 4.5:1), **touch target minimal 48 × 48 dp**, tahan *font scale* 1.3x |

---

## 1. Arah Brand, Nuansa Visual & Prinsip Seamlessness

### 1.1 Identitas Visual — *Calm Slate Blue Minimalism*
- **Tenang & Bersih:** Berbasis *soft off-white* (`#F6F8FA`) dan kartu *cool blue-gray* (`#EDF2F6`) / putih bersih (`#FFFFFF`) dengan border tipis `#DCE4EC` dan bayangan difus lembut agar tidak melelahkan mata saat digunakan menjelang tidur.
- **Kontras Nyaman & Non-Klinis:** CTA utama memakai **Deep Slate Blue (`#1E2E3E` / `#1F3A52`)** dengan teks putih murni yang tegas namun menenangkan. **Hindari merah menyala (`#FF0000` / `#EF4444`)** untuk notifikasi biasa atau state tanaman layu; gunakan *Soft Amber* untuk *offline draft* dan *Muted Rose-Slate* (`#F8ECEB` / `#8C4742`) khusus untuk Report/Hapus/Crisis.
- **Aksen Pendukung Harmonis:** *Soft Sky Blue* (`#4F79A4` / `#93B5D4` / `#D6E5F3`), *Muted Teal-Blue* (`#4E8091`), dan *Dusty Periwinkle* (`#6878A8`) untuk *empathy chips*, *progress bar*, *bar chart*, *toggle*, dan ilustrasi botani *line-art*.

### 1.2 Prinsip Android Seamlessness yang Wajib Diterapkan
1. **Zero-Friction Continuity:** Sesi anonim dipertahankan otomatis; draf refleksi tersimpan lokal (`AutoDraftBadge`) pada `onPause()` / rotasi layar / *app backgrounding*.
2. **Spatial Consistency:** Transisi halus antar layar (*Container Transform* kartu prompt → editor, *Bottom Sheet* untuk Report, Garden Care, dan Crisis Support agar pengguna tidak kehilangan konteks).
3. **Graceful Recovery:** *Skeleton loading* tenang (`#EDF2F6`), *empty state* suportif, *inline retry* tanpa menghapus input, dan *offline queue* dengan `Idempotency-Key`.
4. **48dp Ergonomics & Adaptive Layout:** Semua target sentuh utama (tombol Back, More/Report, Crisis, Filter Pill, EmpathyChip, OptionCard, CTA) minimal **48dp**; CTA utama selalu berada di zona jempol bawah (termasuk *sticky toolbar* saat *soft keyboard* terbuka).
5. **Non-Intrusive Feedback:** Hindari modal blocking penuh; gunakan **`GentleSnackbar`** dengan aksi *Urungkan* (`3,5–4 dtk`) atau *Lihat*.

---

## 2. Design Tokens (Figma Variables & Styles — Calm Blue)

### 2.1 Color Palette (`Calm Blue` Light Utama + Mode `Midnight Slate`)

| Token Figma | HEX (`Calm Blue`) | HEX (`Midnight Slate`) | Penggunaan |
| :--- | :---: | :---: | :--- |
| `color/bg/canvas` | `#F6F8FA` | `#101820` | Background utama seluruh layar (*soft off-white*). |
| `color/bg/surface` | `#FFFFFF` | `#17222D` | Kartu putih bersih (Progress, Consistency, Garden, Bottom Sheet, Selected Option). |
| `color/bg/surface-mist` | `#EDF2F6` | `#1F2D3B` | Kartu opsi default (B/C/D), kartu feed Wall of Empathy, skeleton base. |
| `color/bg/surface-sky` | `#E4EEF6` | `#2A3B4C` | Banner botani Wall, kotak *gentle recovery* Garden, *pinned prompt*, *Auto-Saved*. |
| `color/border/subtle` | `#DCE4EC` | `#2A3B4C` | Border tipis `1pt` kartu, input, filter pill non-aktif. |
| `color/border/focus` | `#4F79A4` | `#93B5D4` | Border `1.5pt` saat OptionCard dipilih atau editor aktif. |
| `color/text/primary` | `#182430` | `#EBF0F5` | Judul, pertanyaan utama, isi refleksi (kontras > 14:1 di atas `#F6F8FA`). |
| `color/text/secondary` | `#5A6B7B` | `#A7B6C5` | Subjudul, helper text, deskripsi kartu, timestamp. |
| `color/text/muted` | `#8A9AA8` | `#A7B6C5` | Placeholder, label hari `Mon–Sun`, counter `114/400`. |
| `color/cta/primary` | `#1E2E3E` | `#93B5D4` | Tombol CTA utama (*deep slate blue* pill), teks on-CTA `#FFFFFF`. |
| `color/cta/pressed` | `#15222E` | `#4F79A4` | State *pressed* tombol CTA utama. |
| `color/accent/sky` | `#4F79A4` | `#93B5D4` | Checkmark terpilih, *toggle ON*, ikon *Relate*, highlight fokus. |
| `color/accent/sky-soft` | `#93B5D4` | `#4F79A4` | Progress bar, batang grafik reguler, lingkaran check-in 7 hari. |
| `color/accent/sky-tint` | `#D6E5F3` | `#2A3B4C` | Pill filter aktif (*Semua*), tab aktif BottomNav, badge huruf A terpilih. |
| `color/accent/slate-mid` | `#3D5E7C` | `#D6E5F3` | Batang puncak grafik konsistensi (Wed/Sat), teks aksen slate. |
| `color/accent/teal-bg` / `teal-text` | `#E3F0F4` / `#4E8091` | `#1D333B` / `#E3F0F4` | Chip *"Semangat ya"* (*selected*) & tag mood *Tenang*. |
| `color/accent/periwinkle-bg` / `text` | `#EAEFF8` / `#6878A8` | `#252B3D` / `#EAEFF8` | Chip *"Peluk virtual"* (*selected*) & tag mood *Lelah*. |
| `color/semantic/offline-bg` / `text` | `#FEF6E8` / `#805723` | `#362B1C` / `#F2CA8C` | *Offline draft badge* & antrean sinkronisasi lokal. |
| `color/semantic/report-bg` / `text` | `#F8ECEB` / `#8C4742` | `#3B2524` / `#E8A8A3` | Aksi Report, Hapus Catatan, & aksen Crisis Support (*tanpa merah menyala*). |

### 2.2 Typography Scale — **Plus Jakarta Sans**

| Token Figma | Weight | Size / Line-Height | Letter Spacing | Penggunaan |
| :--- | :---: | :---: | :---: | :--- |
| `Stillness/Stat Display` | Bold (700) | 32 / 38 pt | -0.5 px | Persentase konsistensi (`92%`), brand title Splash. |
| `Stillness/H1 Question` | SemiBold (600) | 20 / 28 pt | -0.3 px | Pertanyaan Daily Prompt, judul layar Onboarding. |
| `Stillness/H2 Nav` | SemiBold (600) | 17 / 24 pt | -0.2 px | Judul AppBar, judul Bottom Sheet, judul Banner & Level Tanaman. |
| `Stillness/Title` | SemiBold (600) | 15 / 22 pt | 0 px | Label tombol CTA, judul kartu Weekly Consistency & Insight. |
| `Stillness/Body` | Regular (400) | 14 / 21 pt | 0 px | Teks refleksi di Wall of Empathy, Journal, & Detail Refleksi. |
| `Stillness/Body Medium` | Medium (500) | 14 / 20 pt | 0 px | Judul progress card (`Pertanyaan hari ini`), isi ringkasan. |
| `Stillness/Label` | Medium (500) | 13 / 18 pt | +0.1 px | Teks OptionCard A/B/C/D, FilterPill, Toggle label, tombol aksi. |
| `Stillness/Caption` | Medium (500) | 11.5 / 16 pt | +0.15 px | Timestamp, `Question 1 of 1`, label `Mon–Sun`, `EmpathyChip`, `AutoDraftBadge`. |

### 2.3 Spacing (4/8pt Grid), Radius & Elevation
- **Spacing:** `4 / 8 / 12 / 16 / 20 / 24 pt` + **`space/touch-min = 48 pt`**. Margin layar horizontal `20 pt`, padding kartu `14–18 pt`, gap antar kartu `12–14 pt`.
- **Border Radius:** `sm: 8 pt` (badge huruf A/B/C/D), `md: 14 pt` (OptionCard, Toggle Card, Recovery Box, Snackbar), `lg: 18 pt` (Wall Card, Banner, Strip 7 Hari), `xl: 22 pt` (Weekly Consistency, Plant Card), `sheet: 24 pt` (top-only Bottom Sheet), `pill: 999 pt` (CTA Button, FilterPill, EmpathyChip, ToggleSwitch, IconButton48).
- **Elevation:** `Stillness/Cool Card` (`0 4px 16px rgba(30,46,62,0.05)`) dan `Stillness/Sheet Shadow` (`0 -6px 24px rgba(30,46,62,0.10)`).

---

## 3. Komponen Reusable & Component States (`02 — Components Library`)

Seluruh komponen menggunakan Auto-Layout, variable bindings, dan ikon SVG dengan constraint `SCALE`.

| Komponen | Variants & States | Aturan Ergonomi & Perilaku |
| :--- | :--- | :--- |
| **`Button`** | `Default`, `Pressed`, `Disabled`, `Loading`, `Error`, `Offline` | Tinggi **52dp**, `radius/pill`, `#1E2E3E` (default). State `Error` memicu *inline retry* tanpa reset form. |
| **`IconButton48`** | `Back`, `More (⋮)`, `Crisis`, `Profile`, `Refresh`, `Info` | Tepat **48 × 48 dp** lingkaran (`#FFFFFF`/`#E4EEF6`/`#F8ECEB`), mencegah salah ketuk. |
| **`OptionCard`** | `Default`, `Selected`, `Pressed`, `Disabled` | Tinggi **56dp**, badge huruf `A/B/C/D` kiri, checkmark `#4F79A4` kanan pada state `Selected`. |
| **`FilterPill`** | `Active` (`#D6E5F3`), `Default` (`#FFFFFF` + border) | Tinggi **48dp**, horizontal scroll untuk *Semua, Kuliah, Overthinking, Lelah, Harapan*. |
| **`EmpathyChip`** | `Relate`, `Cheer`, `Hug` × `Default`, `Selected` | Tinggi **48dp**; *selected* memakai sky (`#D6E5F3`), teal (`#E3F0F4`), dan periwinkle (`#EAEFF8`) + *optimistic UI* < 50ms. |
| **`ToggleSwitch`** | `Off` (`#DCE4EC`), `On` (`#4F79A4`) | Ukuran 46×26pt di dalam kartu baris ≥ 52dp (`touch target` satu baris penuh). |
| **`AutoDraftBadge`** | `Auto-Saved`, `Offline Draft`, `Inline Retry` | Banner ringan non-intrusif untuk preservasi draf saat *backgrounding*/rotasi/offline. |
| **`PlantIllustration`** | `Healthy` (*Tunas Harapan Level 3*), `Wilted` (*Layu*) | Vektor *line-art* `#1E2E3E` + sapuan biru lembut `#C5D9EB`/`#D6E5F3`; state `Wilted` tetap lembut tanpa merah/ikon mati. |
| **`BottomNavBar`** | `Active=Home \| Wall \| Garden \| Journal` | Tinggi 76pt (termasuk safe area), pill aktif `#D6E5F3`, ikon 20pt. |
| **`GentleSnackbar`** | `Saved + Garden`, `Undo Reaction`, `Report Hidden`, `Offline Queue` | Floating non-blocking (`52dp` tinggi), tampil `3,5–4 dtk` di atas BottomNav. |
| **`ReportBottomSheet`** | 4 pilihan radio + CTA *"Kirim laporan & sembunyikan"* + *"Batal"* | *Instant local hide* + *Undo* 4 detik; tutup via *swipe down*. |
| **`GardenCareSheet`** | 3 poin panduan *Gentle Streak* + CTA *"Mengerti, lanjut merawat"* | Menjelaskan aturan +1 hari, tidak reset ke 0 saat absen, dan pulih lewat 1 refleksi. |
| **`CrisisBottomSheet`** | Disclaimer non-medis + 3 hotline Indonesia + *Grounding 5-4-3-2-1* | **Offline-ready**, terbuka di atas layar aktif tanpa menghapus draf/konteks pengguna. |

---

## 4. Audit Gap Figma & Kelengkapan 6 Alur MVP (`03 — Hi-Fi Screens` · 14 Layar)

### 4.1 Daftar Gap yang Ditemukan & Ditambahkan (Calm Blue v1.0 → v2.0 Complete)

| Area Alur | Gap pada Calm Blue v1.0 | Penambahan di Figma v2.0 |
| :--- | :--- | :--- |
| **1. Splash & Onboarding** | Belum ada layar Splash & alur perkenalan/setup awal anonim. | Ditambahkan **`07 — Splash`** & **`08 — Onboarding`** (intro singkat, nickname & avatar anonim + 48dp Refresh, pilih topik favorit *Kuliah/Overthinking/Lelah/Harapan*, dan pengaturan *Content Warning*). |
| **2. Daily Prompt Feedback** | Berhenti di form input; belum ada state konfirmasi simpan & feedback kebun. | Ditambahkan **`09 — Daily Prompt (Saved Feedback & Garden Update)`** + komponen **`GentleSnackbar (Saved + Garden)`**. |
| **3. Wall Undo & Report** | Report Sheet sudah ada, belum ada komponen toast konfirmasi/undo reaksi & hide. | Ditambahkan **`GentleSnackbar (Undo Reaction & Report Hidden)`** di Library & spesifikasi alur. |
| **4. Garden Recovery & Care** | Baru menampilkan state *Healthy*; belum ada state *Wilted* & modal cara merawat. | Ditambahkan **`10 — Mindfulness Garden (Wilted + Care Sheet)`** & komponen **`GardenCareSheet`**. |
| **5. Journal & Insight** | Seluruh alur riwayat catatan, filter, detail, ubah privasi & hapus belum ada di file Calm Blue. | Ditambahkan **`11 — Journal & Insight`**, **`12 — Detail Refleksi (Privasi & Hapus)`**, serta **`BottomNavBar`** Calm Blue. |
| **6. Profile & Crisis Support** | Halaman Profile, Disclaimer non-medis & Crisis Bottom Sheet belum ada di file Calm Blue. | Ditambahkan **`13 — Profile, Privasi & Disclaimer`** & **`14 — Quick-Access Crisis Bottom Sheet`** + komponen **`CrisisBottomSheet`**. |

### 4.2 Spesifikasi Lengkap 6 Alur Utama + System States

1. **Alur 1 — Splash & Onboarding (`07`, `08`):**
   - `07 — Splash` → `08 — Onboarding` (perkenalan singkat, kartu `Awan Tenang #42` + 48dp Refresh, 48dp chip topik *Kuliah, Overthinking, Lelah, Harapan*, kartu toggle *Content Warning & Filter Aman* + catatan non-medis) → CTA 52dp *"Mulai refleksi"* → masuk ke Home (`01`).
   - *States:* `Loading` pada CTA saat membuat sesi anonim; `Error/Offline` menampilkan *inline retry* hangat tanpa mereset pilihan topik; topik kosong tetap valid (default semua topik).
2. **Alur 2 — Daily Prompt (`01`, `05`, `09`, `06`):**
   - `01 — Daily Prompt`: Progress card (`Question 1 of 1` + bar biru), pertanyaan harian, 4 `OptionCard` A/B/C/D (56dp, state A `Selected`), toggle *"Bagikan anonim ke Wall of Empathy"*, CTA *"Simpan refleksi"*.
   - `05 — Keyboard Open & Offline Draft`: Saat mengetik catatan bebas, `AutoDraftBadge (Offline Draft)` tampil di atas, pertanyaan tersemat ringkas, editor aktif border `#4F79A4` + `● Draf tersimpan otomatis`, dan **sticky 64dp toolbar** (`Privat ▾` 48dp + `Simpan` 48dp) tertambat tepat di atas *soft keyboard*.
   - `09 — Saved Feedback & Garden Update`: Progress bar 100%, kartu *"Tunas Harapan bertumbuh!"*, dan `GentleSnackbar` non-intrusif di atas `BottomNavBar`.
   - *States:* `Loading` skeleton (`06`), `Error` inline retry tanpa hapus draf (`06`), `Offline` antrean lokal (`05`/`06`).
3. **Alur 3 — Wall of Empathy (`02`, `04`, `06`):**
   - `02 — Wall of Empathy`: 48dp `FilterPill` (*Semua, Kuliah, Overthinking, Lelah, Harapan*), banner ilustrasi daun biru *"Kita tumbuh pelan-pelan bersama."*, kartu `#EDF2F6` dengan 48dp `IconButton48 (More)` & 3 `EmpathyChip` 48dp (*"Aku juga ngerasain"*, *"Semangat ya"*, *"Peluk virtual"*), dan CTA *"Bagikan anonim"*.
   - `04 — Report Bottom Sheet`: Dimmed scrim + `ReportBottomSheet` (4 pilihan + instant local hide + `GentleSnackbar` *"Cerita disembunyikan · Urungkan"*).
   - *States:* `Loading` skeleton 3 baris (`06`), `Empty` suportif + tombol *"Tampilkan semua topik"* (`06`), `Offline` cache terakhir + banner lembut.
4. **Alur 4 — Mindfulness Garden (`03`, `10`):**
   - `03 — Mindfulness Garden`: Kartu *Weekly Consistency* (7 batang `Mon–Sun` + **`92% Konsistensi`**), kartu **`Tunas Harapan (Level 3)`** (`PlantIllustration Healthy`) + kotak `#E4EEF6` (*"Tanaman bisa dipulihkan · absen 1 hari tidak mereset progres"*), *7-day check-in strip* (`S M T W T F S`), dan CTA *"Rawat tanaman"*.
   - `10 — Wilted + Care Sheet`: Memperlihatkan `PlantIllustration (Wilted)` di balik scrim + **`GardenCareSheet`** (3 aturan *gentle streak* tanpa menyalahkan).
   - *States:* `Empty` (0 hari: ajakan refleksi pertama), `Loading` shimmer, `Offline` tampilkan status kebun terakhir dari cache lokal.
5. **Alur 5 — Journal & Insight (`11`, `12`, `06`):**
   - `11 — Journal & Insight`: Kartu ringkasan ringan non-klinis (`12 Refleksi Tersimpan`, `92% Konsisten`, pill `Kuliah · 5`, `Tenang · 4`, `Lelah · 3`), 48dp filter (*Semua, Privat, Wall, Des ▾*), dan daftar kartu riwayat Privat/Wall.
   - `12 — Detail Refleksi`: Teks penuh, toggle ubah privasi (*Private ↔ Wall of Empathy*), dan tombol 52dp *"Hapus catatan ini"* (`#F8ECEB` / `#8C4742`) dengan catatan jaminan tidak mengurangi progres kebun.
   - *States:* `Empty` suportif (`06`), `Loading` shimmer, `Offline` baca dari cache lokal (hapus butuh koneksi → snackbar lembut).
6. **Alur 6 — Profile, Privasi & Crisis Support (`13`, `14`):**
   - `13 — Profile & Privasi`: Kartu identitas anonim + 48dp Refresh, pengaturan *Content Warning* & pengingat lembut 21.00, kartu **Disclaimer Non-Medis**, dan tombol 48dp *"Buka Bantuan Krisis (Offline-Ready)"*.
   - `14 — Quick-Access Crisis Bottom Sheet`: Terbuka dari layar mana pun via ikon Crisis 48dp di header **tanpa menutup layar aktif atau menghapus draf**; menyediakan hotline 112/119, Kemenkes, *Into The Light*, dan *Grounding 5-4-3-2-1* secara **100% offline**.

---

## 5. Spesifikasi Prototyping, Transition & Handoff Flutter (`04 — Flow & Handoff Specs`)

| Interaksi / Transisi | Spesifikasi Durasi & Kurva | Perilaku Back & Edge Cases (Flutter) |
| :--- | :--- | :--- |
| **Splash → Onboarding / Home** | Fade `250 ms`, `Curves.easeOut` | Langsung ke Home jika sesi anonim valid tersimpan di `flutter_secure_storage`. |
| **Daily Prompt ↔ Editor (Keyboard)** | Shared *Container Transform* `300 ms`, `Cubic(0.2, 0, 0, 1)` | *Predictive Back* saat teks terisi: **auto-save diam-diam** ke `Hive` (`pending_draft`) + `GentleSnackbar` *"Draf tersimpan"* (tanpa dialog *"Buang?"*). |
| **BottomNav Tab Switch** | Cross-fade `200 ms` | Pertahankan posisi scroll per tab (`PageStorageKey`). Tekan *Back* pada tab non-Home kembali ke tab Home sebelum keluar aplikasi. |
| **Detail Refleksi & Profile** | Slide horizontal `260 ms` (`MaterialPageRoute` / `CupertinoPageRoute`) | Mendukung *edge swipe back* standar Android/iOS. |
| **Report, Care & Crisis Bottom Sheets** | Slide-up `280 ms` (in) / `220 ms` (out) + scrim `#182430` (42%) `180 ms` | Mendukung *swipe down* & tombol *Back*; menutup sheet mengembalikan fokus tepat ke posisi & kursor sebelumnya. |
| **OptionCard & EmpathyChip Tap** | *Optimistic UI* `< 50 ms`, checkmark scale-in `180 ms` + `HapticFeedback.lightImpact()` | Reaksi empati menampilkan `GentleSnackbar` *"Urungkan"* (`3,5 dtk`); Report melakukan *instant local hide* + *"Urungkan"* (`4 dtk`). |
| **Garden Recovery (`Wilted → Healthy`)** | Bloom transition `450 ms`, `Curves.easeOut` (60 fps) | Tanpa modal pop-up blocking; konfirmasi via `GentleSnackbar` *"Refleksi tersimpan · Kebun tumbuh!"*. |
| **Offline, Timeout & Rotasi (`onPause`)** | *Exponential backoff* sinkronisasi (hemat baterai) | Input **tidak pernah di-reset**; disimpan dengan `Idempotency-Key` + `AutoDraftBadge (Offline Draft)` dan disinkronkan otomatis saat online. |

---

## 6. Struktur Pages File Figma (`Stillness — Calm Blue UI/UX`)

1. **`01 — Foundations & Tokens`** — 3 Variable Collections (`Primitives`, `Color [Calm Blue / Midnight Slate]`, `Spacing & Radius`), 8 Text Styles, 2 Effect Styles, & Specimen Board.
2. **`02 — Components Library`** — 16 SVG Icons (`SCALE`), `IconButton48`, `Button` (6 state), `OptionCard` (4 state), `FilterPill`, `ToggleSwitch`, `EmpathyChip` (6 varian), `AutoDraftBadge`, `PlantIllustration` (`Healthy`/`Wilted`), `BottomNavBar`, `GentleSnackbar`, `ReportBottomSheet`, `GardenCareSheet`, `CrisisBottomSheet`.
3. **`03 — Hi-Fi Screens (Calm Blue)`** — 14 layar `390 × 844` tersusun dalam 4 baris rapi (Core Reference, Report & Keyboard/Edge States, Splash/Onboarding/Saved/Care, Journal/Detail/Profile/Crisis).
4. **`04 — Flow & Handoff Specs`** — End-to-End 6-Flow Map, Gap Audit Table, dan Prototype/Transition Flutter Handoff Board.
