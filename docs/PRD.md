# Product Requirements Document (PRD): Stillness

| Metadata | Detail |
| :--- | :--- |
| **Nama Produk** | Stillness |
| **Versi Dokumen** | 1.0 (MVP — Tugas Besar Mobile Programming) |
| **Tanggal** | 30 Desember 2026 |
| **Platform** | Mobile App (Flutter — Android/iOS) + Backend (Firebase atau REST API sesuai kesepakatan tim) |
| **Target Pengguna** | Mahasiswa & dewasa muda (18–26 tahun) |
| **Status** | Draft Siap Eksekusi Tim |

> **Catatan Penting (Non-Medis):** Stillness adalah aplikasi *self-reflection* dan *peer-empathy* ringan, **bukan** layanan diagnosis, konseling klinis, atau pengganti tenaga kesehatan mental profesional.

---

## 1. Ringkasan Produk, Problem Statement & Value Proposition

### 1.1 Problem Statement
Banyak mahasiswa dan dewasa muda ingin meluangkan waktu untuk refleksi diri (*journaling*) demi menjaga kesehatan emosional di tengah tekanan akademik, karier awal, dan dinamika sosial. Namun, ada tiga hambatan utama:
1. **Intimidasi halaman kosong (*blank page anxiety*):** Aplikasi jurnal konvensional menuntut tulisan panjang sehingga pengguna cepat menyerah sebelum mulai.
2. **Rasa kesepian & kelelahan media sosial:** Media sosial arus utama penuh perbandingan sosial, metrik popularitas (like/followers), dan komentar toksik, sehingga tidak aman untuk berbagi kerentanan secara jujur.
3. **Gamifikasi yang menghukum:** Aplikasi pembentuk kebiasaan umumnya memakai *hard streak* yang langsung reset ke 0 saat pengguna melewatkan satu hari, yang justru memicu rasa bersalah (*guilt*) dan *churn*.

### 1.2 Value Proposition
**Stillness** membantu mahasiswa dan dewasa muda membangun kebiasaan refleksi harian yang ringan dan aman dalam **< 2 menit** melalui:
- **Micro-journaling terarah (Daily Prompt):** Satu pertanyaan reflektif singkat setiap hari agar pengguna tidak pernah berhadapan dengan halaman kosong.
- **Ruang empati anonim bebas toksisitas (Wall of Empathy):** Pengguna bebas memilih menyimpan refleksi secara privat atau membagikannya secara anonim, dengan interaksi dibatasi hanya pada **3 reaksi empati terarah** (*"Aku juga ngerasain"*, *"Semangat ya"*, *"Peluk virtual"*)—tanpa komentar bebas dan tanpa kompetisi popularitas.
- **Mindfulness Garden & Gentle Streak:** Konsistensi refleksi divisualisasikan sebagai tanaman yang tumbuh; jika pengguna sedang lelah atau absen, tanaman hanya **layu sementara dan bisa dipulihkan** saat refleksi berikutnya—bukan reset yang menghukum.

### 1.3 User Persona Singkat

#### Persona Utama — "Nadia, 21 tahun (Mahasiswa Semester 5)"
- **Konteks:** Sibuk kuliah, organisasi, dan tugas besar. Sering merasa *overwhelmed* di malam hari sebelum tidur.
- **Kebiasaan digital:** Aktif di HP menjelang tidur (22.00–23.30), lelah membuka media sosial karena memicu *FOMO* dan perbandingan diri.
- **Pain points:** Pernah mencoba *journaling* di buku/aplikasi catatan, tetapi berhenti di hari ke-3 karena bingung mau menulis apa dan merasa gagal saat bolong satu hari.
- **Kebutuhan:** Ruang privat yang menenangkan untuk "mengeluarkan isi kepala" dalam 1–3 kalimat, serta sesekali merasa tidak sendirian tanpa harus curhat ke orang yang mengenalnya.

#### Persona Sekunder — "Bima, 23 tahun (Fresh Graduate / First-Jobber)"
- **Konteks:** Baru transisi dari dunia kampus ke kerja, sering mengalami *imposter syndrome* dan kecemasan ringan.
- **Pain points:** Ragu bercerita ke teman dekat karena takut dianggap mengeluh atau dihakimi.
- **Kebutuhan:** Validasi emosional yang anonim, hangat, dan tidak menuntut percakapan panjang.

---

## 2. Scope MVP vs Out-of-Scope / Phase 2

Agar proyek Tugas Besar selesai tepat waktu dengan kualitas solid, batasan ruang lingkup berikut bersifat mengikat.

| Area | **In-Scope (MVP — Phase 1)** | **Out-of-Scope / Phase 2** |
| :--- | :--- | :--- |
| **Autentikasi & Identitas** | Onboarding anonim (Device/Anonymous Auth) + alias acak otomatis/pilih avatar botani sederhana + *content warning* & persetujuan disclaimer non-medis. | Login Google/Apple, sinkronisasi lintas perangkat penuh, profil publik, sistem *follow/friend*. |
| **Refleksi Harian** | 1 *Daily Prompt* per hari (rotasi bank prompt), input micro-journal teks singkat (maks. 280–500 karakter) + opsional label suasana hati (*mood tag*). | Prompt adaptif berbasis AI, *voice-to-text*, unggah foto/media, *custom prompt* oleh pengguna. |
| **Privasi & Komunitas** | Pilihan per entri: **Private Journal** (hanya terlihat oleh penulis) atau **Wall of Empathy** (anonim, feed kronologis/acak terbatas). Reaksi dibatasi ke 3 tombol empati: *"Aku juga ngerasain"*, *"Semangat ya"*, *"Peluk virtual"*. | Kolom komentar teks bebas, DM/chat 1-on-1, *trending/leaderboard*, berbagi ke media sosial eksternal (Instagram Story card). |
| **Mindfulness Garden** | 1 tanaman/kebun visual dengan state bertahap (Benih → Tunas → Mekar → Rimbun) + state **Layu (*wilted*)** jika absen ≥ 2 hari dan **Pulih** kembali setelah 1 refleksi baru (*gentle streak*). | Toko item/dekorasi, gacha bibit langka, koleksi multi-bioma, *co-op garden* bersama teman. |
| **Riwayat Refleksi** | Daftar & tampilan kalender sederhana riwayat refleksi pengguna (status Private/Shared), baca detail, dan hapus entri. | Analisis sentimen AI, grafik statistik mood tahunan kompleks, ekspor PDF/CSV terenkripsi. |
| **Moderasi & Keamanan** | Filter kata otomatis (blocklist kata kasar, SARA, PII seperti nomor HP/email/@handle, dan *trigger* eksplisit) sebelum posting ke Wall; tombol **Report** dengan *auto-hide* lokal instan + *auto-hide* global setelah ambang laporan (mis. ≥ 3 laporan unik). | Panel admin web moderasi penuh berbasis ML/NLP, sistem *appeal* banding otomatis. |
| **Crisis Support** | Disclaimer non-medis saat onboarding & di Pengaturan; tombol/halaman akses cepat **Bantuan Krisis** (daftar hotline & rujukan darurat); deteksi kata kunci krisis secara *non-judgmental* yang memunculkan kartu bantuan. | Konsultasi langsung dengan psikolog di dalam aplikasi, integrasi panggilan darurat otomatis. |
| **Notifikasi** | Opsional 1 pengingat harian lokal (*local notification*) dengan nada lembut, bisa dimatikan kapan saja. | Push notification berbasis perilaku kompleks atau notifikasi real-time tiap reaksi masuk. |

---

## 3. Arsitektur Informasi (Alur Layar Utama MVP)

1. **Onboarding Flow (First-Time User):**
   `Splash` → `Welcome & Value` → `Content Warning & Disclaimer Non-Medis` (wajib centang setuju) → `Setup Identitas Anonim` (alias acak + izin notifikasi opsional) → `Home`.
2. **Bottom Navigation (4 Tab Utama):**
   - **Beranda / Refleksi (`Today`):** Kartu *Daily Prompt* hari ini, status singkat tanaman, tombol cepat tulis refleksi, serta ikon akses cepat **Bantuan Krisis** di header/pojok aman.
   - **Wall of Empathy (`Wall`):** Feed kartu refleksi anonim dari pengguna lain + 3 tombol reaksi empati + menu titik tiga untuk *Report* / *Sembunyikan*.
   - **Mindfulness Garden (`Garden`):** Visual kebun/tanaman, indikator *gentle streak* (total hari tumbuh, status segar/layu, panduan pemulihan).
   - **Riwayat (`History`):** Daftar/kalender arsip refleksi pribadi (ikon gembok untuk Private, ikon komunitas untuk Shared), pengaturan pengingat, disclaimer, dan halaman Bantuan Krisis.

---

## 4. User Stories & Acceptance Criteria (Given / When / Then)

### Fitur 1: Onboarding Anonim & Content Warning
> **User Story 1.1:** Sebagai pengguna baru, saya ingin masuk secara anonim tanpa mendaftar dengan nama asli atau email agar saya merasa aman menulis refleksi jujur sejak hari pertama.
> **User Story 1.2:** Sebagai pengguna baru, saya ingin memahami batasan aplikasi dan peringatan konten sebelum menggunakan Stillness agar saya tahu ini bukan layanan medis dan siap secara emosional saat membaca Wall of Empathy.

- **AC 1.1 — Sesi Anonim Otomatis**
  - **Given** pengguna membuka aplikasi Stillness untuk pertama kalinya dan belum memiliki sesi tersimpan,
  - **When** pengguna menyelesaikan langkah onboarding dan menekan tombol *"Mulai dengan Anonim"*,
  - **Then** sistem membuat identitas anonim (`anon_user_id`) dan nama alias acak (mis. *"Daun Tenang #42"*) tanpa meminta nama asli, email, atau nomor telepon, lalu mengarahkan pengguna ke layar Beranda.
- **AC 1.2 — Persetujuan Content Warning & Disclaimer Non-Medis**
  - **Given** pengguna berada di layar *Content Warning & Disclaimer*,
  - **When** pengguna belum mencentang kotak persetujuan bahwa Stillness bukan layanan medis/terapi dan konten Wall berasal dari sesama pengguna,
  - **Then** tombol *"Lanjutkan"* tetap dalam keadaan nonaktif (*disabled*) hingga pengguna mencentang persetujuan tersebut.
- **AC 1.3 — Sesi Persisten**
  - **Given** pengguna sudah menyelesaikan onboarding sebelumnya,
  - **When** pengguna menutup dan membuka ulang aplikasi,
  - **Then** aplikasi langsung memuat layar Beranda menggunakan `anon_user_id` yang sama tanpa mengulang onboarding.

---

### Fitur 2: Daily Prompt (Micro-Journaling)
> **User Story 2.1:** Sebagai mahasiswa yang lelah dan bingung memulai tulisan, saya ingin melihat satu pertanyaan refleksi singkat setiap hari agar saya bisa menyelesaikan journaling dalam waktu kurang dari 2 menit.

- **AC 2.1 — Menampilkan Prompt Harian**
  - **Given** pengguna membuka tab Beranda pada tanggal hari ini,
  - **When** halaman selesai dimuat,
  - **Then** sistem menampilkan 1 *Daily Prompt* aktif untuk hari tersebut (berdasarkan tanggal lokal perangkat atau jadwal server) beserta area input teks dan penghitung karakter (mis. batas 400 karakter).
- **AC 2.2 — Validasi Input Ringan**
  - **Given** pengguna berada di form *Daily Prompt*,
  - **When** pengguna menekan *"Simpan"* saat kolom teks kosong atau hanya berisi spasi,
  - **Then** sistem mencegah penyimpanan dan menampilkan pesan lembut (mis. *"Tulis sedikit saja—satu kalimat juga cukup."*).
- **AC 2.3 — Batas Karakter & Opsional Mood Tag**
  - **Given** pengguna sedang mengetik refleksi,
  - **When** panjang teks mencapai batas maksimum (400 karakter) dan pengguna memilih opsional 1 *mood tag* (mis. *Lelah, Tenang, Cemas, Bersyukur, Campur Aduk*),
  - **Then** sistem membatasi input tidak melebihi 400 karakter dan menyimpan teks beserta *mood tag* (atau `null` jika tidak dipilih).
- **AC 2.4 — Refleksi Hari Ini Sudah Diisi**
  - **Given** pengguna telah menyelesaikan *Daily Prompt* untuk hari ini,
  - **When** pengguna kembali ke tab Beranda di hari yang sama,
  - **Then** sistem menampilkan status *"Refleksi hari ini selesai"* beserta pratinjau singkat refleksi tersebut dan tombol untuk melihat di Riwayat (opsional: tombol *"Tulis refleksi tambahan privat"* jika tim ingin mengizinkan >1 entri/hari, namun progres kebun tetap dihitung maks. 1x/hari).

---

### Fitur 3: Pilihan Private Journal vs Wall of Empathy
> **User Story 3.1:** Sebagai penulis refleksi, saya ingin memilih apakah tulisan saya disimpan secara privat atau dibagikan secara anonim ke Wall of Empathy agar saya memegang kendali penuh atas privasi saya.
> **User Story 3.2:** Sebagai pembaca Wall of Empathy, saya ingin memberikan dukungan hangat tanpa tekanan merangkai komentar agar interaksi komunitas tetap aman dan menenangkan.

- **AC 3.1 — Default Aman ke Private Journal**
  - **Given** pengguna telah menulis refleksi pada form *Daily Prompt*,
  - **When** pengguna melihat opsi tujuan penyimpanan,
  - **Then** opsi **Private Journal** terpilih secara *default*, dan terdapat opsi eksplisit **Bagikan Anonim ke Wall of Empathy** dengan penjelasan singkat bahwa hanya teks refleksi dan alias anonim yang tampil.
- **AC 3.2 — Isolasi Data Private Journal**
  - **Given** pengguna memilih **Private Journal** dan menekan *"Simpan"*,
  - **When** refleksi berhasil disimpan ke backend/penyimpanan,
  - **Then** entri ditandai `visibility = "private"`, muncul di Riwayat pengguna, dan **tidak pernah** dikirim atau muncul di feed Wall of Empathy pengguna lain.
- **AC 3.3 — Publikasi ke Wall of Empathy**
  - **Given** pengguna memilih **Bagikan ke Wall of Empathy**, lolos filter moderasi kata, dan menekan *"Simpan & Bagikan"*,
  - **When** permintaan berhasil diproses,
  - **Then** entri tersimpan dengan `visibility = "public_anonymous"`, muncul di Riwayat pengguna dengan label *Dibagikan*, dan dapat tampil di feed Wall of Empathy tanpa identitas pribadi maupun tombol komentar teks.
- **AC 3.4 — Reaksi Empati Terarah (Tanpa Komentar Bebas)**
  - **Given** pengguna melihat sebuah kartu refleksi di Wall of Empathy,
  - **When** pengguna mengetuk salah satu dari 3 tombol reaksi: **"Aku juga ngerasain"**, **"Semangat ya"**, atau **"Peluk virtual"**,
  - **Then** tombol berubah ke state aktif (*selected*), reaksi tersimpan (maksimal 1x per jenis reaksi per pengguna per postingan, dapat di-*toggle* batal), dan UI tidak menampilkan kolom komentar atau peringkat popularitas.

---

### Fitur 4: Mindfulness Garden & Gentle Streak
> **User Story 4.1:** Sebagai pengguna yang ingin menjaga rutinitas tanpa merasa bersalah, saya ingin melihat kebun/tanaman saya tumbuh dari refleksi harian dan hanya layu sementara (bukan reset ke nol) jika saya sempat absen.

- **AC 4.1 — Pertumbuhan Tanaman Saat Refleksi Harian**
  - **Given** pengguna belum melakukan refleksi hari ini dan status tanaman saat ini *Segar*,
  - **When** pengguna menyimpan refleksi harian (baik Private maupun Wall of Empathy),
  - **Then** sistem menambahkan +1 progres refleksi (`total_reflections_days`), memperbarui `last_reflection_date`, dan menaikkan tahap pertumbuhan tanaman bila ambang tahap tercapai (mis. Hari 1: Benih, Hari 3: Tunas, Hari 7: Kuncup, Hari 14: Mekar).
- **AC 4.2 — Tanaman Layu (Bukan Reset Menghukum)**
  - **Given** pengguna tidak mencatat refleksi selama ≥ 2 hari berturut-turut (`hari_ini - last_reflection_date >= 2`),
  - **When** pengguna membuka tab Mindfulness Garden,
  - **Then** visual tanaman berubah ke state **Layu (*wilted*)**, jumlah total hari tumbuh (`total_reflections_days`) dan tahap tanaman **tidak di-reset ke 0**, serta muncul pesan empatik (mis. *"Tidak apa-apa sempat beristirahat. Satu refleksi singkat hari ini akan menyegarkan tanamanmu kembali."*).
- **AC 4.3 — Pemulihan Tanaman (*Recovery*)**
  - **Given** tanaman pengguna sedang berada pada state **Layu (*wilted*)**,
  - **When** pengguna menyelesaikan 1 refleksi harian baru,
  - **Then** state tanaman segera kembali menjadi **Segar (*healthy*)** pada tahap pertumbuhan yang sudah dicapai sebelumnya, disertai animasi/umpan balik visual penyiraman lembut.

---

### Fitur 5: Riwayat Refleksi
> **User Story 5.1:** Sebagai pengguna, saya ingin meninjau kembali refleksi yang pernah saya tulis dan menghapus entri tertentu jika berubah pikiran agar saya dapat mengamati perjalanan emosional saya dengan rasa kontrol penuh.

- **AC 5.1 — Daftar & Filter Riwayat**
  - **Given** pengguna telah menyimpan minimal 1 refleksi,
  - **When** pengguna membuka tab Riwayat,
  - **Then** sistem menampilkan daftar refleksi urut dari yang terbaru dengan tanggal, cuplikan prompt & jawaban, *mood tag* (jika ada), serta lencana status (*Privat* atau *Wall of Empathy* beserta ringkasan reaksi empati yang diterima).
- **AC 5.2 — Melihat Detail & Menghapus Refleksi**
  - **Given** pengguna membuka detail salah satu entri di Riwayat,
  - **When** pengguna menekan *"Hapus"* lalu mengonfirmasi pada dialog konfirmasi,
  - **Then** entri dihapus dari Riwayat; jika entri tersebut sebelumnya dibagikan ke Wall of Empathy, entri juga dihapus dari feed publik. Total progres Mindfulness Garden tetap terjaga atau mengikuti aturan konsisten (rekomendasi: tidak menghukum pengguna dengan menurunkan tahap tanaman).
- **AC 5.3 — Empty State Riwayat**
  - **Given** pengguna belum pernah menulis refleksi,
  - **When** pengguna membuka tab Riwayat,
  - **Then** sistem menampilkan *empty state* yang ramah beserta tombol CTA *"Tulis Refleksi Pertamamu"*.

---

### Fitur 6: Moderasi Kata & Sistem Report
> **User Story 6.1:** Sebagai pengguna Wall of Empathy, saya ingin terlindungi dari konten kasar, SARA, data pribadi, atau pemicu berbahaya, serta bisa melaporkan postingan bermasalah secara instan.

- **AC 6.1 — Filter Kata Otomatis Pra-Publikasi (Wall Only)**
  - **Given** pengguna memilih **Bagikan ke Wall of Empathy** dan mengetik teks yang mengandung kata dalam daftar blokir (*profanity* berat, ujaran kebencian/SARA, ajakan menyakiti diri, atau pola PII seperti nomor HP/email/handle `@username`),
  - **When** pengguna menekan *"Simpan & Bagikan"*,
  - **Then** sistem menolak publikasi ke Wall, menampilkan penjelasan lembut alasan penolakan, dan menawarkan dua opsi: **Edit Tulisan** atau **Simpan sebagai Private Journal** (agar refleksi pribadi pengguna tetap tidak hilang).
- **AC 6.2 — Melaporkan Postingan di Wall of Empathy**
  - **Given** pengguna menemukan postingan yang tidak pantas atau memicu ketidaknyamanan di Wall of Empathy,
  - **When** pengguna mengetuk menu titik tiga → *"Laporkan"* → memilih alasan (mis. *Ujaran kebencian/kasar*, *Informasi pribadi/spam*, *Konten memicu/membahayakan*, *Lainnya*) dan mengirim laporan,
  - **Then** postingan tersebut **segera disembunyikan secara lokal** dari feed pelapor, laporan tercatat di backend (1 laporan unik per pengguna per postingan), dan pengguna mendapat konfirmasi terima kasih.
- **AC 6.3 — Auto-Hide Global Berdasarkan Ambang Laporan**
  - **Given** sebuah postingan di Wall of Empathy telah dilaporkan oleh ≥ 3 pengguna anonim berbeda,
  - **When** laporan ke-3 diterima oleh backend,
  - **Then** status postingan otomatis berubah menjadi `hidden_under_review` sehingga tidak lagi muncul di feed Wall of Empathy semua pengguna hingga ditinjau moderator/tim.

---

### Fitur 7: Crisis Support & Disclaimer Non-Medis
> **User Story 7.1:** Sebagai pengguna yang mungkin sedang mengalami krisis emosional berat, saya ingin bisa mengakses kontak bantuan profesional dengan cepat dan mendapat arahan yang hangat bila tulisan saya mengindikasikan kondisi darurat.

- **AC 7.1 — Akses Cepat 1–2 Ketukan ke Bantuan Krisis**
  - **Given** pengguna berada di layar Beranda, Wall of Empathy, atau Pengaturan/Riwayat,
  - **When** pengguna mengetuk ikon/tautan **"Butuh Bantuan?" / "Bantuan Krisis"**,
  - **Then** aplikasi membuka halaman *Crisis Support* berisi: disclaimer non-medis yang jelas, panduan langkah menenangkan diri singkat (mis. *grounding* 5-4-3-2-1), serta daftar kontak bantuan darurat/kesehatan mental Indonesia yang dapat langsung ditekan (tautan telepon/WhatsApp/situs resmi, mis. Layanan Darurat 112/119, layanan konseling Kemenkes/puskesmas terdekat, atau direktori *Into The Light Indonesia*).
- **AC 7.2 — Deteksi Lembut Kata Kunci Krisis (*Self-Harm / Suicide*)**
  - **Given** pengguna menulis refleksi yang mengandung kata kunci indikator krisis berat (mis. keinginan mengakhiri hidup atau menyakiti diri),
  - **When** pengguna menekan *"Simpan"* (baik Private maupun Wall),
  - **Then** sistem menampilkan modal **Dukungan Krisis** bernada empatik dan tidak menghakimi dengan tombol langsung menuju halaman *Crisis Support*; selain itu, postingan tersebut **diblokir dari publikasi ke Wall of Empathy** (hanya dapat disimpan secara privat) demi mencegah efek penularan (*contagion effect*) pada pembaca lain.

---

## 5. Kontrak Data & Catatan Teknis Ringkas (Stack-Agnostic)

Bagian ini memudahkan tim Flutter & Backend (baik memakai **Firebase Firestore + Cloud Functions** maupun **REST API + PostgreSQL/MySQL**) agar sepakat pada entitas inti:

| Entitas | Field Inti | Catatan Implementasi |
| :--- | :--- | :--- |
| **`anon_users`** | `id`, `alias_name`, `avatar_seed`, `accepted_disclaimer_at`, `created_at` | Tanpa PII (tidak menyimpan nama asli, email, no HP, lokasi presisi). |
| **`daily_prompts`** | `id`, `date_key` (YYYY-MM-DD), `prompt_text`, `category` | Bisa disimpan di backend + *fallback cache* lokal agar tetap jalan saat koneksi lemah. |
| **`reflections`** | `id`, `user_id`, `prompt_id`, `content`, `mood_tag`, `visibility` (`private` \| `public_anonymous`), `moderation_status` (`active` \| `hidden_under_review` \| `deleted`), `report_count`, `created_at` | **Wajib keamanan query:** API/Firestore Rules harus memastikan entri `private` hanya bisa dibaca oleh `user_id` pemiliknya. |
| **`empathy_reactions`** | `id`, `reflection_id`, `user_id`, `reaction_type` (`relate` \| `cheer` \| `hug`), `created_at` | Unique constraint `(reflection_id, user_id, reaction_type)` untuk mencegah spam reaksi. |
| **`garden_states`** | `user_id`, `total_active_days`, `growth_stage` (1–4), `health_status` (`healthy` \| `wilted`), `last_reflection_date` | Evaluasi `wilted` dihitung saat app dibuka berdasarkan selisih hari dari `last_reflection_date`. |
| **`reports`** | `id`, `reflection_id`, `reporter_user_id`, `reason`, `created_at` | Unique constraint `(reflection_id, reporter_user_id)`. Trigger *auto-hide* saat `report_count >= 3`. |

---

## 6. Non-Functional Requirements (NFR) Singkat

1. **Performa:** Waktu muat Beranda & Wall of Empathy < 2 detik pada jaringan 4G; simpan refleksi terasa instan (*optimistic UI* atau indikator progres ringan).
2. **Privasi & Keamanan Data:** Komunikasi wajib HTTPS/TLS; tidak ada PII yang dikumpulkan; `anon_user_id` tidak boleh terekspos ke klien lain di Wall of Empathy (hanya `alias_name` atau ID postingan).
3. **Ketenangan Visual (UX & Aksesibilitas):** Palet warna lembut/rendah saturasi, kontras teks memenuhi standar keterbacaan (min. WCAG AA 4.5:1), copywriting bebas bahasa menghakimi, dan tidak ada angka *vanity metrics* yang mencolok di Wall.
4. **Ketersediaan Dasar:** Halaman *Crisis Support* dan bank *fallback* prompt tetap dapat diakses meski perangkat sedang *offline*.

---

## 7. Metrik Keberhasilan (Success Metrics)

Metrik dibagi menjadi dua horizon: **Pilot/Evaluasi Tubes (2 minggu pengujian dengan 20–50 pengguna uji)** dan **Target Pasca-Rilis Awal (Beta)**.

| Kategori | Metrik | Definisi / Rumus | Target Pilot Tubes | Target Beta Awal |
| :--- | :--- | :--- | :--- | :--- |
| **Activation & Completion** | **Daily Prompt Completion Rate** | `(Jumlah sesi pengguna yang membuka prompt & berhasil simpan refleksi) / (Jumlah sesi yang membuka layar prompt) × 100%` | **≥ 65%** | **≥ 55%** |
| **Activation & Completion** | **Onboarding Completion Rate** | `(Pengguna baru yang selesai hingga Beranda) / (Pengguna baru yang membuka aplikasi) × 100%` | **≥ 80%** | **≥ 75%** |
| **Retention** | **Day-7 Retention (D7)** | `% pengguna yang kembali membuka & mencatat refleksi pada hari ke-7 (atau rentang hari 6–8) sejak hari pertama` | **≥ 30%** | **≥ 25%** |
| **Retention (Gentle Streak)** | **Garden Recovery Rate** | `(Pengguna dengan tanaman layu yang kembali berefleksi & memulihkan tanaman dalam 7 hari) / (Total pengguna yang tanamannya sempat layu) × 100%` | **≥ 40%** | **≥ 35%** |
| **Community Engagement** | **Empathy Reaction Rate** | `% pengunjung tab Wall of Empathy yang memberikan minimal 1 reaksi empati per sesi` | **≥ 50%** | **≥ 40%** |
| **Safety & Moderation** | **Report Rate** | `(Jumlah postingan Wall yang dilaporkan) / (Total postingan yang tayang di Wall) × 100%` | **< 5%** (dan 100% laporan ditangani/auto-hide sesuai aturan) | **< 2%** |
| **Safety & Moderation** | **Pre-Publish Filter Catch Rate** | Jumlah percobaan posting mengandung kata terlarang/PII yang berhasil dicegah sebelum tayang (dipantau sebagai guardrail kualitas blocklist). | 0 konten uji berbahaya lolos saat QA | Dipantau mingguan |

---

## 8. Risiko Etika, Keamanan & Mitigasi

Karena Stillness menyentuh ranah kesehatan emosional dan komunitas anonim, risiko berikut **wajib** dimitigasi sejak MVP:

| Risiko | Dampak | Tingkat | Strategi Mitigasi Konkret di MVP |
| :--- | :--- | :---: | :--- |
| **1. Salah kaprah sebagai alat medis/terapi** | Pengguna dalam krisis klinis menunda mencari pertolongan profesional karena mengandalkan aplikasi. | **Tinggi** | Disclaimer non-medis wajib disetujui saat onboarding, tercantum di Pengaturan & halaman Bantuan Krisis; hindari istilah klinis seperti *"terapi"*, *"sembuh"*, atau *"diagnosis"* di seluruh UI. |
| **2. Konten krisis berat (*self-harm* / bunuh diri) di Wall** | Risiko keselamatan penulis dan efek penularan (*emotional contagion*) pada pembaca lain. | **Tinggi** | Deteksi kata kunci krisis memblokir publikasi ke Wall of Empathy (tetap boleh disimpan privat) sekaligus menampilkan kartu *Crisis Support* bernada lembut + kontak hotline darurat yang selalu tersedia *offline*. |
| **3. Penyalahgunaan anonimitas (toksisitas, spam, ujaran kebencian)** | Merusak rasa aman psikologis di Wall of Empathy. | **Tinggi** | Tidak ada kolom komentar bebas (hanya 3 reaksi empati terarah); filter kata blokir pra-publikasi; tombol Report dengan *instant local hide* + *auto-hide* global pada ≥ 3 laporan; *rate limiting* (mis. maks. 1–2 postingan Wall/hari per user). |
| **4. Kebocoran identitas / *doxxing* tidak sengaja (PII)** | Pengguna menulis nama lengkap, kampus/kelas spesifik, akun medsos, atau nomor HP di postingan publik. | **Sedang** | Regex filter pra-publikasi untuk mendeteksi nomor telepon, email, URL, dan `@handle`; pengingat mikro di layar posting: *"Pastikan tidak mencantumkan nama asli atau kontak pribadi."* |
| **5. Kebocoran akses data Private Journal** | Pengguna kehilangan kepercayaan total bila jurnal pribadi bocor ke API publik. | **Tinggi** | Pemisahan ketat `visibility` di level server/Security Rules (bukan hanya filter di sisi Flutter); pengujian unit/integrasi khusus akses *unauthorized* pada entri privat sebelum rilis. |
| **6. *Emotional guilt* dari mekanik gamifikasi** | Pengguna merasa gagal jika melewatkan refleksi, bertentangan dengan tujuan ketenangan. | **Sedang** | Mekanik *gentle streak* (tanaman layu bukan mati/reset ke 0); tidak ada notifikasi bernada menekan/FOMO; pengguna dapat mematikan pengingat harian kapan saja. |

---

## 9. Checklist Kesiapan Eksekusi Tim Tubes

- [ ] **Tim Produk / UI-UX:** Finalisasi wireframe 4 tab utama + ilustrasi 4 tahap tanaman (+ 1 state layu) + daftar final 30 *Daily Prompts* awal + verifikasi nomor/tautan hotline krisis Indonesia yang masih aktif.
- [ ] **Tim Mobile (Flutter):** Setup struktur proyek, autentikasi anonim, penyimpanan lokal (*local cache* + notifikasi lokal), implementasi UI 7 fitur inti.
- [ ] **Tim Backend (Firebase / REST API):** Setup skema entitas, aturan privasi ketat untuk `private` journal, *endpoint* moderasi kata + *rate limit* + *auto-hide* laporan.
- [ ] **QA / Testing:** Uji seluruh skenario **Given/When/Then** di Bagian 4, termasuk *negative test* (konten kata kasar, PII, kata kunci krisis, akses entri privat user lain, dan simulasi absen ≥ 2 hari untuk *gentle streak*).
