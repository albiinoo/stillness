# Software Requirements Specification (SRS): Stillness

| Metadata | Detail |
| :--- | :--- |
| **Nama Sistem** | Stillness — Aplikasi Mobile Refleksi Harian, Wall of Empathy & Mindfulness Garden |
| **Versi Dokumen** | 1.0 (Standar IEEE 830 / ISO/IEC/IEEE 29148 — Tugas Besar Mobile Programming) |
| **Tanggal** | 30 Desember 2026 |
| **Dokumen Referensi** | [PRD — Stillness (v1.0)](./PRD.md) |
| **Platform Target** | Mobile App (Flutter — Android & iOS) + Backend (Firebase atau REST API) |
| **Status** | Siap Review & Implementasi Tim |

---

## 1. Pendahuluan

### 1.1 Tujuan Dokumen
Dokumen SRS ini mendefinisikan kebutuhan fungsional, non-fungsional, batasan sistem, aturan validasi data, serta strategi penanganan *error* dan kondisi *offline* untuk aplikasi mobile **Stillness** versi MVP. Dokumen ini menjadi acuan teknis bagi tim pengembang (Flutter & Backend), desainer UI/UX, dan QA dalam merancang, mengimplementasikan, serta menguji sistem.

### 1.2 Ruang Lingkup Sistem
**Stillness** adalah aplikasi mobile non-medis untuk refleksi harian singkat (*micro-journaling*) bagi mahasiswa dan dewasa muda. Sistem menyediakan:
- Sesi anonim tanpa identitas pribadi (PII) disertai *content warning* & disclaimer non-medis.
- *Daily Prompt* harian dengan opsi penyimpanan **Private Journal** atau berbagi anonim ke **Wall of Empathy**.
- Interaksi komunitas aman terbatas pada 3 reaksi empati terarah tanpa komentar bebas.
- **Mindfulness Garden** dengan mekanisme *gentle streak* (layu tanpa reset menghukum).
- Riwayat refleksi, moderasi kata/PII + pelaporan (*report & auto-hide*), serta akses cepat **Crisis Support**.

### 1.3 Definisi Aktor

| Aktor | Deskripsi |
| :--- | :--- |
| **Pengguna Baru (`New Anonymous User`)** | Pengguna yang baru menginstal aplikasi dan belum menyelesaikan onboarding serta persetujuan disclaimer. |
| **Pengguna Terdaftar Anonim (`Authenticated Anonymous User`)** | Pengguna yang telah memiliki `anon_user_id` aktif di perangkat dan menyetujui *content warning* & disclaimer. |
| **Sistem / Backend (`System`)** | Layanan otomatis (Firebase/REST API + *local scheduler*) yang mengelola rotasi prompt, filter kata, evaluasi *garden state*, dan *auto-hide* laporan. |
| **Moderator (`Admin/Moderator` — Operasional Ringan)** | Anggota tim/pengelola yang meninjau entri berstatus `hidden_under_review` di backend/console. |

### 1.4 Skala Prioritas (MoSCoW)
- **Must:** Wajib ada agar MVP dapat dirilis dan memenuhi tujuan inti & keamanan.
- **Should:** Sangat dianjurkan untuk melengkapi pengalaman pengguna MVP; dapat disederhanakan jika waktu kritis.
- **Could:** Nilai tambah ringan di MVP bila kapasitas sprint mencukupi.

---

## 2. Functional Requirements (FR)

### 2.1 Autentikasi Anonim, Onboarding & Content Warning

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-01** | **Persetujuan Content Warning & Disclaimer Non-Medis** | **Must** | Pengguna Baru | Interaksi centang (*checkbox*) persetujuan disclaimer non-medis & peringatan konten Wall. | Sistem memvalidasi status centang; tombol *"Lanjutkan"* tetap nonaktif sebelum dicentang. Saat disetujui, sistem mencatat *timestamp* persetujuan (`accepted_disclaimer_at`). | Tombol *"Lanjutkan"* aktif; pengguna berpindah ke tahap pembuatan sesi anonim. |
| **FR-02** | **Pembuatan Sesi & Identitas Anonim** | **Must** | Pengguna Baru, Sistem | Aksi menekan *"Mulai dengan Anonim"* (opsional: klik acak ulang alias/avatar botani). | Sistem memanggil *Anonymous Auth* (Firebase Anonymous Auth / endpoint token anonim REST), menghasilkan `anon_user_id` unik, menetapkan `alias_name` acak + `avatar_seed`, menyimpan profil tanpa PII di backend dan token sesi di penyimpanan aman lokal (*secure storage*). | Sesi anonim aktif; pengguna diarahkan ke layar Beranda (`Today`). |
| **FR-03** | **Persistensi & Auto-Restore Sesi Anonim** | **Must** | Pengguna Terdaftar Anonim, Sistem | Aksi membuka aplikasi. | Sistem membaca token sesi lokal dan memverifikasi validitas sesi anonim (atau menggunakan sesi lokal *cached* bila *offline*). | Aplikasi langsung membuka layar Beranda tanpa mengulang onboarding. |

### 2.2 Daily Prompt (Micro-Journaling)

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-04** | **Pengambilan & Penampilan Daily Prompt** | **Must** | Pengguna Terdaftar Anonim, Sistem | Tanggal lokal perangkat (`YYYY-MM-DD`). | Sistem mengambil 1 *Daily Prompt* aktif untuk `date_key` hari ini dari backend; jika jaringan tidak tersedia, sistem mengambil prompt dari *local fallback cache*. Sistem juga memeriksa apakah pengguna sudah mengisi refleksi hari ini. | Kartu *Daily Prompt* hari ini tampil beserta area input teks, penghitung karakter (`0/400`), dan status selesai (jika sudah diisi). |
| **FR-05** | **Input Micro-Journal & Pemilihan Mood Tag** | **Must** | Pengguna Terdaftar Anonim | Teks refleksi (1–400 karakter) dan opsional 1 `mood_tag` (*Lelah, Tenang, Cemas, Bersyukur, Campur Aduk*). | Sistem menghitung panjang karakter secara *real-time*, menolak kelebihan > 400 karakter, dan menyimpan draf sementara di memori lokal saat pengguna mengetik agar tidak hilang jika aplikasi berpindah ke *background*. | Teks dan *mood tag* siap dikirim ke alur penyimpanan refleksi. |
| **FR-06** | **Pengingat Refleksi Harian Opsional** | **Could** | Pengguna Terdaftar Anonim, Sistem | Toggle aktif/nonaktif pengingat + pilihan jam pengingat (default mis. 21:00). | Sistem menjadwalkan *local notification* harian dengan salinan pesan lembut (non-FOMO) menggunakan plugin notifikasi lokal Flutter; membatalkan jadwal bila dimatikan. | Notifikasi lokal muncul sesuai jadwal jika diaktifkan, tanpa melacak perilaku eksternal. |

### 2.3 Posting Refleksi (Private vs Wall of Empathy) & Riwayat

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-07** | **Pemilihan Visibilitas & Penyimpanan Refleksi** | **Must** | Pengguna Terdaftar Anonim, Sistem | `prompt_id`, `content`, `mood_tag` (opsional), dan `visibility` (default: `private`; pilihan eksplisit: `public_anonymous`). | Sistem memvalidasi isi teks (tidak kosong/whitespace), menjalankan pemeriksaan kata kunci krisis (**FR-20**), dan—jika `public_anonymous`—menjalankan filter moderasi kata & PII (**FR-16**) serta cek *rate limit* publikasi. Jika lolos, sistem menyimpan entri ke entitas `reflections` dan memicu pembaruan kebun (**FR-13**). | Refleksi tersimpan; tampilan Beranda berubah ke status selesai hari ini disertai umpan balik lembut. |
| **FR-08** | **Isolasi Akses Private Journal** | **Must** | Sistem | Permintaan baca entri refleksi dengan token sesi pengguna. | Backend (Security Rules / middleware otorisasi API) memverifikasi bahwa dokumen dengan `visibility = "private"` hanya dikembalikan apabila `reflection.user_id == requester.user_id`. | Entri privat hanya dapat diakses oleh pemiliknya; akses dari pengguna lain ditolak (`403 Forbidden` / *permission denied*). |
| **FR-09** | **Menampilkan Riwayat Refleksi Pengguna** | **Must** | Pengguna Terdaftar Anonim | Permintaan buka tab Riwayat + opsional filter (`Semua`, `Privat`, `Wall of Empathy`). | Sistem mengambil daftar entri milik `anon_user_id` diurutkan descending berdasarkan `created_at` (dengan paginasi, mis. 20 item/halaman) beserta agregat jumlah reaksi empati untuk entri yang dibagikan. | Daftar/kalender riwayat tampil (atau *empty state* + CTA jika belum ada entri). |
| **FR-10** | **Detail & Penghapusan Refleksi** | **Must** | Pengguna Terdaftar Anonim | `reflection_id` dan konfirmasi hapus dari dialog. | Sistem memverifikasi kepemilikan entri, lalu melakukan penghapusan (*hard delete* atau *soft delete* `moderation_status = "deleted"`). Jika entri berstatus `public_anonymous`, entri otomatis tidak lagi tampil di Wall of Empathy. Progres `garden_states` tidak diturunkan. | Entri hilang dari Riwayat dan Wall; notifikasi konfirmasi singkat tampil. |

### 2.4 Wall of Empathy & Reaksi Empati Terarah

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-11** | **Menampilkan Feed Wall of Empathy** | **Must** | Pengguna Terdaftar Anonim | Permintaan buka/refresh tab `Wall` + cursor paginasi. | Sistem mengambil entri `reflections` dengan syarat `visibility = "public_anonymous"` AND `moderation_status = "active"`, mengecualikan entri yang pernah dilaporkan/disembunyikan oleh pengguna saat ini. Response API hanya menyertakan `reflection_id`, `alias_name`, `avatar_seed`, `prompt_text`, `content`, `mood_tag`, `created_at`, dan status reaksi pengguna—**tanpa** `user_id` penulis dan tanpa fitur komentar. | Daftar kartu refleksi anonim tampil kronologis/acak terbatas dengan 3 tombol reaksi empati. |
| **FR-12** | **Memberi & Membatalkan Reaksi Empati Terarah** | **Must** | Pengguna Terdaftar Anonim | `reflection_id` dan `reaction_type` ∈ `{relate, cheer, hug}` (*"Aku juga ngerasain"*, *"Semangat ya"*, *"Peluk virtual"*). | Sistem menerapkan *optimistic UI* dan melakukan operasi *upsert/delete* pada `empathy_reactions` dengan *unique key* `(reflection_id, user_id, reaction_type)`. Pengguna dapat mengaktifkan atau men-*toggle* batal tiap jenis reaksi. | State tombol reaksi berubah aktif/nonaktif secara konsisten dan tersimpan di backend tanpa menampilkan peringkat popularitas. |

### 2.5 Mindfulness Garden & Gentle Streak

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-13** | **Pembaruan Progres Tanaman dari Refleksi Harian** | **Must** | Sistem | Event penyimpanan refleksi baru + `date_key` hari ini. | Jika `last_reflection_date != hari_ini`, sistem menambah `total_active_days += 1`, memperbarui `last_reflection_date = hari_ini`, menetapkan `health_status = "healthy"`, dan menghitung `growth_stage` berdasarkan ambang (Tahap 1 Benih: 1–2 hari; Tahap 2 Tunas: 3–6 hari; Tahap 3 Kuncup: 7–13 hari; Tahap 4 Mekar: ≥ 14 hari). Refleksi tambahan pada hari yang sama tidak menggandakan kenaikan hari. | Data `garden_states` terbarui; umpan balik pertumbuhan/penyiraman tampil ke pengguna. |
| **FR-14** | **Evaluasi State Layu (*Wilted*) Tanpa Reset Menghukum** | **Must** | Sistem, Pengguna Terdaftar Anonim | Tanggal lokal saat pengguna membuka aplikasi/tab `Garden` + `last_reflection_date`. | Sistem menghitung selisih hari `delta = hari_ini - last_reflection_date`. Jika `total_active_days > 0` dan `delta >= 2`, sistem menetapkan `health_status = "wilted"` **tanpa mengubah atau mereset** `total_active_days` maupun `growth_stage`. | Tab `Garden` menampilkan visual tanaman layu beserta pesan empatik dan ajakan lembut untuk berefleksi hari ini. |
| **FR-15** | **Pemulihan Tanaman (*Garden Recovery*)** | **Must** | Pengguna Terdaftar Anonim, Sistem | Penyimpanan 1 refleksi harian baru saat `health_status == "wilted"`. | Sistem mengubah `health_status` dari `"wilted"` menjadi `"healthy"`, tetap mempertahankan `growth_stage` & menambahkan `+1` pada `total_active_days`. | Visual tanaman kembali segar disertai animasi/umpan balik pemulihan lembut. |

### 2.6 Moderasi Kata, Filter PII & Sistem Report

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-16** | **Filter Kata Terlarang & Deteksi PII Pra-Publikasi** | **Must** | Sistem | Teks refleksi yang akan dibagikan ke Wall (`visibility = "public_anonymous"`). | Sistem menormalisasi teks (lowercase, penghapusan spasi/karakter pengelabuan sederhana) lalu mencocokkan terhadap: (a) *blocklist* kata kasar berat, SARA, dan konten berbahaya; serta (b) pola regex PII (nomor HP Indonesia/internasional, email, URL, dan `@handle`). Validasi berjalan di klien (umpan balik cepat) **dan** wajib divalidasi ulang di backend. | Jika terdeteksi pelanggaran: publikasi ke Wall ditolak dengan pesan lembut dan 2 aksi (**Edit Tulisan** atau **Simpan sebagai Private Journal**). Jika bersih: lanjut publikasi. |
| **FR-17** | **Pelaporan Postingan Wall of Empathy** | **Must** | Pengguna Terdaftar Anonim | `reflection_id` dan `reason` ∈ `{hate_or_profanity, pii_or_spam, triggering_or_harmful, other}`. | Sistem segera menambahkan `reflection_id` ke daftar sembunyi lokal pengguna (*instant local hide*), lalu mengirim laporan ke `reports` dengan *unique constraint* `(reflection_id, reporter_user_id)` dan menambah `report_count` pada `reflections`. | Postingan langsung hilang dari feed pelapor; muncul konfirmasi *"Terima kasih telah menjaga ruang ini tetap aman."* |
| **FR-18** | **Auto-Hide Global & Antrean Tinjauan Moderator** | **Must** | Sistem, Moderator | Event penambahan laporan pada `reports`. | Ketika `report_count >= 3` dari pengguna anonim unik, backend secara atomik mengubah `reflections.moderation_status` menjadi `"hidden_under_review"`. Moderator dapat melihat daftar entri tersembunyi di console backend untuk memutuskan `active` kembali atau `deleted`. | Postingan otomatis disembunyikan dari feed seluruh pengguna hingga ditinjau moderator. |

### 2.7 Crisis Support & Disclaimer Non-Medis

| ID | Nama Kebutuhan | Prioritas | Aktor | Input | Proses | Output |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| **FR-19** | **Halaman Akses Cepat Crisis Support (*Offline-Ready*)** | **Must** | Pengguna Terdaftar Anonim / Pengguna Baru | Ketukan pada ikon/tautan **"Bantuan Krisis"** dari Beranda, Wall, atau Pengaturan/Riwayat. | Aplikasi memuat data statis bawaan (*bundled asset*) halaman *Crisis Support* tanpa bergantung pada koneksi internet, menampilkan disclaimer non-medis, teknik *grounding* singkat (5-4-3-2-1), serta tombol aksi langsung (`tel:` / `https:`) ke layanan darurat & kesehatan mental Indonesia (112/119, layanan Kemenkes/puskesmas, direktori *Into The Light Indonesia*). | Halaman *Crisis Support* terbuka < 0,5 detik baik dalam kondisi *online* maupun *offline*. |
| **FR-20** | **Deteksi Lembut Kata Kunci Krisis (*Self-Harm / Suicide*)** | **Must** | Sistem | Teks refleksi saat tombol *"Simpan"* ditekan (baik Private maupun Wall). | Sistem mencocokkan teks dengan daftar kata/frasa indikator krisis berat (*self-harm* / ideasi bunuh diri). Jika terdeteksi: (a) sistem **memblokir publikasi ke Wall** (hanya mengizinkan penyimpanan privat agar mencegah *contagion effect*), dan (b) memicu modal **Dukungan Krisis** bernada empatik. | Modal *Dukungan Krisis* muncul dengan tombol 1-ketukan ke **FR-19** dan opsi lanjut simpan privat; postingan tidak pernah masuk ke Wall. |
| **FR-21** | **Tampilan Ulang Disclaimer & Privasi di Pengaturan** | **Should** | Pengguna Terdaftar Anonim | Ketukan menu *"Tentang & Batasan Aplikasi"* di tab Riwayat/Pengaturan. | Aplikasi menampilkan teks lengkap disclaimer non-medis, kebijakan anonimitas (nol PII), dan informasi bahwa data akun anonim terikat pada perangkat di versi MVP. | Pengguna dapat meninjau ulang batasan aplikasi kapan saja. |

---

## 3. Non-Functional Requirements (NFR)

| ID | Kategori | Spesifikasi Kebutuhan Terukur | Cara Verifikasi |
| :--- | :--- | :--- | :--- |
| **NFR-01** | **Performa — Waktu Muat & Respons** | • *Cold start* aplikasi hingga layar Beranda tampil ≤ **3,0 detik** pada perangkat kelas menengah.<br>• Muat feed Wall of Empathy (20 item) dan Riwayat ≤ **2,0 detik** pada jaringan 4G.<br>• Respons lokal (ketuk reaksi empati, buka *Crisis Support*, transisi tab) ≤ **300 ms**. | Pengujian *profiling* Flutter DevTools & *benchmark* jaringan 4G ter-throttle. |
| **NFR-02** | **Performa — Efisiensi Resource** | Ukuran paket instalasi (APK/IPA) rilis ditargetkan ≤ **50 MB**; animasi pertumbuhan/pemulihan tanaman berjalan stabil pada **60 fps** tanpa *jank* signifikan. | Build release inspection & frame rendering profiler. |
| **NFR-03** | **Ketersediaan (*Availability*)** | Layanan backend tersedia ≥ **99,0%** selama masa operasional/pilot Tubes. Fitur inti tertentu (*Crisis Support*, tampilan *fallback Daily Prompt*, dan membaca cache Riwayat lokal) harus tetap tersedia **100% saat perangkat *offline***. | Monitoring *uptime* backend + uji mode pesawat (*airplane mode*). |
| **NFR-04** | **Keamanan & Privasi Data Sensitif** | • Seluruh komunikasi klien–server wajib terenkripsi menggunakan **HTTPS / TLS 1.2+**.<br>• **Zero-PII Collection:** Sistem dilarang meminta atau menyimpan nama asli, email, nomor HP, alamat, atau lokasi GPS.<br>• Token sesi anonim disimpan di *encrypted secure storage* perangkat (`flutter_secure_storage` — Android Keystore / iOS Keychain).<br>• Entri `visibility = "private"` dilindungi oleh *server-side authorization* (Firestore Security Rules atau JWT middleware) dan **tidak pernah** dikirim dalam *payload* Wall.<br>• Response feed Wall tidak boleh membocorkan `user_id` penulis maupun alamat IP. | Audit Security Rules/API, inspeksi *network payload* (Charles/DevTools), dan *negative penetration test* akses lintas akun. |
| **NFR-05** | **Keamanan — Anti-Abuse & Rate Limiting** | Backend membatasi publikasi ke Wall of Empathy maksimal **2 postingan per `anon_user_id` per 24 jam** dan membatasi permintaan *report* atau *reaction* berulang secara abnormal (*rate limit* per token/IP). | Pengujian integrasi pengiriman permintaan melebihi batas. |
| **NFR-06** | **Aksesibilitas & Ketenangan UX** | • Kontras warna teks terhadap latar memenuhi minimal **WCAG 2.1 Level AA** (rasio ≥ 4.5:1 untuk teks normal, ≥ 3:1 untuk teks besar/ikon).<br>• Area sentuh (*touch target*) semua tombol utama (termasuk 3 tombol reaksi empati dan tombol *Crisis Support*) minimal **44 × 44 dp/pt**.<br>• Mendukung penskalaan huruf sistem (*Dynamic Type / Text Scale Factor* hingga 1.3x) tanpa *text overflow* yang memotong tombol aksi.<br>• Seluruh *copywriting* bebas istilah klinis/menghakimi. | *Accessibility audit* Flutter Semantics, uji kontras, dan uji *font scaling* di perangkat nyata/emulator. |
| **NFR-07** | **Kompatibilitas Perangkat Mobile** | • **Android:** Mendukung minimal **Android 8.0 (API Level 26)** hingga versi stabil terbaru.<br>• **iOS:** Mendukung minimal **iOS 14.0** hingga versi stabil terbaru.<br>• **Responsivitas Layar:** Tampilan adaptif tanpa *overflow* pada layar potret mulai lebar **360 dp** (layar kecil) hingga **430 dp+** (layar besar), menghormati `SafeArea` (notch/gesture bar). | Pengujian di emulator & perangkat fisik Android/iOS berbagai rasio layar. |

---

## 4. Batasan Sistem, Aturan Validasi Data & Penanganan Error / Offline

### 4.1 Batasan Sistem & Asumsi (*System Constraints & Assumptions*)
1. **Batasan Non-Medis:** Aplikasi tidak menyediakan diagnosis, skor klinis (seperti PHQ-9/GAD-7), konsultasi psikolog, maupun pemanggilan darurat otomatis; pengguna selalu diarahkan ke layanan profesional eksternal untuk kondisi krisis.
2. **Identitas Terikat Perangkat (MVP):** Karena autentikasi bersifat anonim tanpa email/password, menghapus aplikasi (*uninstall*) atau membersihkan data perangkat akan menghilangkan akses ke `anon_user_id` lama beserta Riwayat dan kebunnya. Risiko ini wajib dijelaskan secara transparan di layar Pengaturan/Onboarding.
3. **Stack Fleksibel Tim:** Aplikasi klien wajib dibangun menggunakan **Flutter (Dart)**. Backend dapat menggunakan **Firebase (Auth Anonim, Firestore, Cloud Functions)** atau **REST API (Node.js/Express, Go, Laravel, atau FastAPI + PostgreSQL/MySQL)** selama memenuhi seluruh kontrak data dan aturan keamanan di SRS ini.
4. **Keterbatasan Moderasi Berbasis Kata Kunci:** Filter kata otomatis berbasis daftar kata & regex dapat memiliki *false positive* atau *false negative*; oleh karena itu sistem mewajibkan pertahanan berlapis (tanpa komentar bebas + *report* + *auto-hide* global + opsi simpan privat).
5. **Zona Waktu Hari Refleksi:** Penentuan pergantian hari (*Daily Prompt* & *gentle streak*) menggunakan tanggal lokal perangkat (`YYYY-MM-DD`) agar konsisten dengan ritme tidur pengguna, dengan toleransi penyimpanan *timestamp* UTC di backend.

### 4.2 Aturan Validasi Data (*Data Validation Rules*)

Validasi wajib diterapkan di sisi klien (Flutter) untuk umpan balik cepat **dan** divalidasi ulang di sisi backend untuk keamanan data.

| Entitas / Field | Tipe & Format | Aturan Validasi | Pesan Umpan Balik / Perilaku Penolakan |
| :--- | :--- | :--- | :--- |
| `reflections.content` | `String` (UTF-8) | Wajib diisi; setelah `trim()` panjang **1–400 karakter**; karakter kontrol non-cetak dihapus; tidak boleh hanya spasi/baris baru. | Kosong: *"Tulis sedikit saja—satu kalimat juga cukup."*<br>Lebih dari 400: Input dibatasi di klien; backend mengembalikan `400 Bad Request`. |
| `reflections.mood_tag` | `Enum` (Nullable) | Opsional (`null` diperbolehkan). Jika diisi, harus salah satu dari: `tired`, `calm`, `anxious`, `grateful`, `mixed`. | Nilai di luar enum ditolak backend (`400 Bad Request`). |
| `reflections.visibility` | `Enum` | Wajib diisi; hanya `private` atau `public_anonymous`. Default klien: `private`. | Nilai tidak valid ditolak backend (`400 Bad Request`). |
| `reflections.content` *(Filter PII — Wall Only)* | Regex Pattern | Ditolak bila cocok dengan pola: nomor telepon (`(\+62\|08)[0-9\-\s]{8,14}`), email (`[\w.-]+@[\w.-]+\.\w+`), URL (`https?://\|www\.`), atau *handle* medsos (`@[a-zA-Z0-9_.]{3,}`). | *"Demi keamanan privasimu, hapus info kontak atau akun media sosial sebelum berbagi ke Wall, atau simpan secara privat."* |
| `reflections.content` *(Filter Moderasi — Wall Only)* | Blocklist | Pencocokan kata kasar berat, SARA, dan ujaran kebencian (case-insensitive, normalisasi karakter pengulangan). | *"Beberapa kata mungkin kurang nyaman di Wall of Empathy. Kamu bisa mengeditnya atau menyimpannya di Private Journal."* |
| `reflections.content` *(Filter Krisis — Semua Visibilitas)* | Crisis Keyword List | Pencocokan frasa indikasi *self-harm* / bunuh diri. | Memicu modal **Dukungan Krisis**; jika `visibility == public_anonymous`, publikasi Wall diblokir dan diarahkan ke Private + Bantuan Krisis. |
| `empathy_reactions.reaction_type` | `Enum` | Wajib salah satu dari `relate`, `cheer`, `hug`. Unique per `(reflection_id, user_id, reaction_type)`. | Nilai tidak valid ditolak (`400`). Pengiriman ganda bertindak sebagai *toggle* / *idempotent*. |
| `reports.reason` | `Enum` | Wajib salah satu dari `hate_or_profanity`, `pii_or_spam`, `triggering_or_harmful`, `other`. Unique per `(reflection_id, reporter_user_id)`. | Laporan kedua oleh pengguna yang sama pada postingan sama diabaikan secara *idempotent* (`200/409` tanpa menambah `report_count`). |
| `anon_users.alias_name` | `String` | Dibangkitkan sistem (kombinasi kata botani/alam + angka, maks. 32 karakter); pengguna tidak memasukkan teks bebas agar tidak mengandung PII/kata kasar. | Tidak menerima input bebas dari pengguna pada MVP. |

### 4.3 Penanganan Error & Offline State (*Error Handling & Offline Resilience*)

Prinsip umum: seluruh pesan kesalahan harus ditulis dengan **bahasa manusia yang tenang, singkat, tidak teknis, dan menyertakan aksi pemulihan** (seperti tombol *"Coba Lagi"* atau *"Simpan di Perangkat"*).

| Skenario / Kondisi | Deteksi Sistem | Penanganan di Aplikasi (Flutter) | Penanganan di Backend / Data |
| :--- | :--- | :--- | :--- |
| **1. Tidak Ada Koneksi Internet saat Buka Aplikasi** | Connectivity check / `SocketException` | Tampilkan banner halus *"Kamu sedang offline"*. Tetap tampilkan Beranda dengan *fallback Daily Prompt* lokal, Riwayat dari *local cache*, status terakhir Garden, serta halaman **Crisis Support** penuh. | Tidak ada panggilan paksa; sinkronisasi otomatis dijalankan saat koneksi kembali. |
| **2. Offline saat Membuka Wall of Empathy** | Network failure | Tampilkan *cache* terakhir (jika ada, dengan indikator waktu) atau tampilan *offline state* ramah + tombol *"Muat Ulang"*. Tombol reaksi dinonaktifkan lembut atau memberi pesan *"Butuh koneksi untuk mengirim reaksi."* | — |
| **3. Offline / Timeout saat Menyimpan Refleksi** | Timeout (> 10 detik) / Network error | Teks refleksi **tidak boleh hilang**: simpan otomatis sebagai draf lokal (`pending_draft` / *local outbox*) dan beri pesan *"Koneksi sedang terputus. Tulisanmu aman tersimpan sebagai draf—ketuk Coba Lagi saat online."* | Permintaan menggunakan `client_request_id` (*idempotency key*) agar percobaan ulang tidak menghasilkan duplikasi refleksi atau kenaikan kebun ganda. |
| **4. Server Error (`5xx`) / Layanan Sibuk** | HTTP 500–503 / Firestore unavailable | Tampilkan pesan tenang (*"Maaf, ruang ini sedang sedikit sibuk. Coba beberapa saat lagi ya."*) dengan tombol *"Coba Lagi"*; pertahankan input pengguna di form. | Catat log error tanpa mencatat isi teks refleksi privat pengguna (*privacy-safe logging*). |
| **5. Sesi / Token Anonim Kedaluwarsa (`401`)** | HTTP 401 / Auth expired | Lakukan *silent token refresh* secara otomatis di latar belakang. Jika gagal permanen, beri penjelasan tenang sebelum meminta inisialisasi ulang sesi. | Reject akses terproteksi; sediakan mekanisme refresh token standar. |
| **6. Melebihi Rate Limit Wall (`429`)** | HTTP 429 | Tampilkan pesan ramah (*"Kamu sudah berbagi ke Wall hari ini. Kamu tetap bisa menyimpan refleksi ini di Private Journal."*) dan tawarkan tombol langsung **Simpan sebagai Privat**. | Tolak publikasi ke Wall; tetap izinkan penyimpanan `private`. |
| **7. Postingan Wall Sudah Dihapus / Disembunyikan saat Diberi Reaksi (`404`)** | HTTP 404 / Not found | Hapus kartu tersebut secara halus dari daftar lokal dan tampilkan *snackbar* ringan (*"Tulisan ini sudah tidak tersedia."*). | Kembalikan `404 Not Found` secara bersih. |

---

## 5. Traceability Matrix (User Stories ↔ Functional Requirements)

Matriks berikut memetakan setiap *User Story* dari [PRD Stillness](./PRD.md) ke *Functional Requirements* (FR), *Acceptance Criteria* (AC) PRD, serta *Non-Functional Requirements* (NFR) terkait untuk memastikan 100% cakupan tanpa celah.

| ID User Story (PRD) | Ringkasan User Story | Functional Requirements (FR) | AC PRD Terkait | NFR Utama Terkait | Prioritas |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **US 1.1** | Masuk secara anonim tanpa nama asli/email | **FR-02**, **FR-03** | AC 1.1, AC 1.3 | NFR-01, NFR-04, NFR-07 | Must |
| **US 1.2** | Memahami batasan non-medis & *content warning* sebelum masuk | **FR-01**, **FR-21** | AC 1.2 | NFR-06 | Must |
| **US 2.1** | Melihat 1 *Daily Prompt* singkat harian (< 2 menit) | **FR-04**, **FR-05**, **FR-06** | AC 2.1 – AC 2.4 | NFR-01, NFR-03, NFR-06 | Must *(FR-06: Could)* |
| **US 3.1** | Memilih simpan sebagai Private Journal atau bagikan anonim ke Wall | **FR-07**, **FR-08** | AC 3.1 – AC 3.3 | NFR-04, NFR-05 | Must |
| **US 3.2** | Memberi dukungan hangat di Wall tanpa kolom komentar bebas | **FR-11**, **FR-12** | AC 3.4 | NFR-01, NFR-04, NFR-06 | Must |
| **US 4.1** | Melihat kebun tumbuh & layu sementara tanpa reset menghukum | **FR-13**, **FR-14**, **FR-15** | AC 4.1 – AC 4.3 | NFR-02, NFR-03, NFR-06 | Must |
| **US 5.1** | Meninjau riwayat refleksi & menghapus entri kapan saja | **FR-09**, **FR-10** | AC 5.1 – AC 5.3 | NFR-01, NFR-04 | Must |
| **US 6.1** | Terlindungi dari kata kasar/SARA/PII & bisa melaporkan postingan | **FR-16**, **FR-17**, **FR-18** | AC 6.1 – AC 6.3 | NFR-04, NFR-05 | Must |
| **US 7.1** | Akses cepat bantuan profesional & arahan hangat saat kondisi krisis | **FR-19**, **FR-20**, **FR-21** | AC 7.1, AC 7.2 | NFR-01, NFR-03, NFR-06 | Must |

---

## 6. Ringkasan Kesiapan Implementasi & Uji (QA Sign-Off)

- **Total Kebutuhan Fungsional:** 21 FR (**19 Must**, **1 Should** [`FR-21`], **1 Could** [`FR-06`]).
- **Total Kebutuhan Non-Fungsional:** 7 NFR terukur (Performa, Resource, Ketersediaan/Offline, Keamanan & Zero-PII, Anti-Abuse, Aksesibilitas WCAG AA, dan Kompatibilitas Android 8.0+ / iOS 14.0+).
- **Prioritas Pengujian Kritis Sebelum Demo Tubes:**
  1. Uji isolasi `visibility = "private"` di sisi backend (**FR-08**, **NFR-04**).
  2. Uji filter kata kasar/PII dan deteksi kata kunci krisis (**FR-16**, **FR-20**).
  3. Uji *auto-hide* global pada laporan ke-3 dari 3 akun anonim unik (**FR-17**, **FR-18**).
  4. Uji *gentle streak* (simulasi absen ≥ 2 hari → `wilted` tanpa reset → pulih dengan 1 refleksi) (**FR-13**–**FR-15**).
  5. Uji *airplane mode* untuk memastikan *Crisis Support* dan *fallback* prompt tetap berjalan (**FR-19**, **NFR-03**).
