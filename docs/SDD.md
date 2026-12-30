# Software Design Document (SDD): Stillness

| Metadata | Detail |
| :--- | :--- |
| **Nama Sistem** | Stillness — Aplikasi Mobile Refleksi Harian, Wall of Empathy & Mindfulness Garden |
| **Versi Dokumen** | 1.0 (MVP — Tugas Besar Mobile Programming) |
| **Tanggal** | 30 Desember 2026 |
| **Dokumen Referensi** | [PRD — Stillness](./PRD.md) · [SRS — Stillness](./SRS.md) |
| **Arsitektur Target** | Mobile Client (Flutter) + Modular Monolith REST API (Node.js/FastAPI/Laravel/Go) + PostgreSQL/MySQL *(dengan catatan ekuivalen Firebase)* |
| **Status** | Siap Implementasi Tim |

---

## 1. High-Level Architecture & Alur Komunikasi Komponen

Untuk tim mahasiswa (3–5 orang) dengan tenggat satu semester, arsitektur **Modular Monolith Backend + Feature-First Flutter Client** adalah pilihan paling bersih, mudah di-debug, murah di-deploy, namun tetap memenuhi seluruh persyaratan privasi (`Zero-PII`, isolasi jurnal privat) dan keandalan *offline* pada SRS.

### 1.1 Diagram Arsitektur Sistem

```mermaid
flowchart LR
    subgraph CLIENT["Flutter Mobile App (Android & iOS)"]
        UI["Presentation Layer\n(4 Tab Screens + Onboarding + Crisis)"]
        STATE["State Management\n(Riverpod / Cubit)"]
        LOCALGUARD["Client Pre-Check\n(Trim, 400 Char, Regex PII & Crisis Hint)"]
        CACHE["Local Persistence\n(Secure Storage, Hive/SQLite, Bundled Crisis JSON)"]
        NOTIF["Local Notification\n(Daily Gentle Reminder)"]
        UI --> STATE
        STATE --> LOCALGUARD
        STATE --> CACHE
        STATE --> NOTIF
    end

    subgraph API["Backend Modular Monolith (HTTPS / TLS 1.2+)"]
        GW["API Router + Auth Middleware\n(Anonymous JWT & Rate Limiter)"]
        AUTH["Auth & User Service\n(Anon ID, Alias Generator)"]
        REFLECT["Prompt & Reflection Service\n(Private vs Wall Isolation)"]
        MOD["Moderation & Crisis Guard\n(Blocklist, Regex PII, Crisis Keywords)"]
        WALL["Wall, Empathy & Report Service\n(Feed, Toggle Reaction, Auto-Hide >= 3)"]
        GARDEN["Garden State Engine\n(Growth Stages, Wilted & Recovery)"]
        GW --> AUTH
        GW --> REFLECT
        GW --> WALL
        GW --> GARDEN
        REFLECT --> MOD
        REFLECT --> GARDEN
    end

    subgraph DATA["Database & Operational Store"]
        DB[("Relational DB\nPostgreSQL / MySQL")]
        RL[("Rate-Limit / Cache\nRedis atau Tabel DB")]
        ADMIN["Console Moderator\n(Tinjau hidden_under_review)"]
    end

    STATE -->|"HTTPS JSON + Bearer JWT"| GW
    AUTH --> DB
    REFLECT --> DB
    WALL --> DB
    GARDEN --> DB
    GW --> RL
    ADMIN -->|"Review & Update Status"| DB
```

### 1.2 Tanggung Jawab & Alur Komunikasi Antar Komponen

1. **Flutter Mobile Client → Backend API (HTTPS/TLS 1.2+):**
   - Semua panggilan API membawa header `Authorization: Bearer <access_token>` (kecuali `/auth/anonymous` dan `/crisis-resources`).
   - Permintaan mutasi penting (`POST /reflections`) menyertakan `Idempotency-Key` (`client_request_id`) agar retry saat koneksi tidak stabil tidak menggandakan data maupun progres kebun.
2. **Auth & Middleware Layer:**
   - Memverifikasi JWT anonim (`sub = user_id`), menerapkan *rate limiter* (maks. 2 posting Wall/24 jam per user), dan mengekstrak `requester_user_id` secara terpercaya di server (klien tidak pernah boleh menyuntikkan `user_id` orang lain).
3. **Moderation & Crisis Guard (Server-Side Mandatory):**
   - Meskipun Flutter melakukan *pre-check* cepat untuk UX, backend **wajib** menjalankan ulang validasi panjang teks, deteksi kata kunci krisis, *blocklist* kata kasar/SARA, serta regex PII sebelum menyetujui `visibility = public_anonymous`.
4. **Database & Operational Storage:**
   - Seluruh 7 entitas disimpan pada satu database relasional (**PostgreSQL** atau **MySQL**) menggunakan transaksi ACID, khususnya saat menyimpan refleksi + memperbarui `gardens`, dan saat mencatat `reports` + memicu *auto-hide* (`report_count >= 3`).
   - *Catatan Adaptasi Firebase:* Jika tim memilih **Firebase**, `API + Auth` dipetakan ke **Firebase Anonymous Auth + Cloud Functions** (untuk moderasi, rate limit, dan auto-hide), sedangkan `Database` menggunakan **Cloud Firestore** dengan **Firestore Security Rules** ketat pada field `visibility == "private"`.

---

## 2. User Flow & Screen Flow

### 2.1 Ringkasan Alur Layar Terstruktur

1. **Startup & Gatekeeper (`SplashScreen`):**
   - Cek token sesi lokal di `flutter_secure_storage`.
   - **Belum ada sesi:** masuk ke alur Onboarding (`WelcomeScreen` → `ContentWarningScreen` dengan wajib centang disclaimer non-medis → `AnonSetupScreen` pilih/acak alias botani & opsi pengingat → `MainShell`).
   - **Sudah ada sesi:** *auto-restore* sesi (atau mode *offline* terbatas) langsung ke `MainShell` tab **Beranda (`Today`)**.
2. **Tab 1 — Beranda (`TodayScreen`):**
   - Menampilkan sapaan lembut, ringkasan singkat status tanaman, ikon akses cepat **Bantuan Krisis**, dan kartu **Daily Prompt** hari ini.
   - Mengetuk kartu prompt membuka `ReflectionComposerScreen` (input ≤ 400 karakter, pilih *mood tag* opsional, pilih visibilitas default **Private** vs **Wall of Empathy**).
   - Saat disimpan: jika terdeteksi kata kunci krisis → tampil `CrisisSupportModal` (blokir Wall, tawarkan ke `CrisisSupportScreen` atau simpan Private); jika melanggar filter kata/PII Wall → dialog lembut pilih *Edit* atau *Simpan Privat*; jika sukses → umpan balik pertumbuhan/pemulihan tanaman.
3. **Tab 2 — Wall of Empathy (`WallScreen`):**
   - Feed kartu refleksi anonim (tanpa nama asli, tanpa kolom komentar).
   - Pengguna dapat mengetuk 3 reaksi empati (*Aku juga ngerasain*, *Semangat ya*, *Peluk virtual*) atau membuka menu titik tiga → `ReportBottomSheet` (*instant local hide*).
4. **Tab 3 — Mindfulness Garden (`GardenScreen`):**
   - Menampilkan ilustrasi tahap tanaman (Benih → Tunas → Kuncup → Mekar) dan status `healthy` atau `wilted` (*gentle streak* tanpa reset).
   - Jika `wilted`, tampil tombol CTA lembut langsung ke `ReflectionComposerScreen` untuk memulihkan tanaman.
5. **Tab 4 — Riwayat & Pengaturan (`HistoryScreen`):**
   - Daftar/kalender refleksi pengguna (filter: Semua / Privat / Wall) → ketuk entri membuka `ReflectionDetailScreen` (lihat reaksi diterima & opsi **Hapus**).
   - Ikon gerigi membuka `SettingsScreen` (pengingat harian lokal, disclaimer & kebijakan privasi, akses ke `CrisisSupportScreen`).

### 2.2 Diagram User Flow & Screen Flow

```mermaid
flowchart TD
    START["Buka Aplikasi (SplashScreen)"] --> CHECK{"Token Anonim & Disclaimer Ada?"}
    CHECK -- "Tidak" --> WELCOME["WelcomeScreen"]
    WELCOME --> CW["ContentWarningScreen\n(Wajib Centang Disclaimer Non-Medis)"]
    CW --> ANON["AnonSetupScreen\n(Generate Alias & Opsional Pengingat)"]
    ANON --> SHELL["MainShell (4 Tab Navigasi)"]
    CHECK -- "Ya" --> SHELL

    SHELL --> TODAY["Tab 1: TodayScreen\n(Daily Prompt & Status Kebun)"]
    SHELL --> WALL["Tab 2: WallScreen\n(Feed Anonim + 3 Reaksi Empati)"]
    SHELL --> GARDEN["Tab 3: GardenScreen\n(Visual Tanaman & Gentle Streak)"]
    SHELL --> HIST["Tab 4: HistoryScreen\n(Arsip Refleksi + Pengaturan)"]

    TODAY -->|"Ketuk Tulis Refleksi"| COMP["ReflectionComposerScreen\n(Teks <= 400, Mood, Private/Wall)"]
    GARDEN -->|"CTA Pulihkan Tanaman Layu"| COMP

    COMP -->|"Tekan Simpan"| CRISISCHK{"Deteksi Kata Krisis?"}
    CRISISCHK -- "Ya" --> CRISISMOD["CrisisSupportModal\n(Blokir Wall + Opsi Bantuan / Simpan Privat)"]
    CRISISMOD -->|"Buka Bantuan"| CRISISPAGE["CrisisSupportScreen\n(Offline-Ready Hotline & Grounding)"]
    CRISISMOD -->|"Tetap Simpan Privat"| SAVED["Simpan Refleksi + Update Garden"]

    CRISISCHK -- "Tidak" --> VISCHK{"Pilih Wall of Empathy?"}
    VISCHK -- "Ya" --> MODCHK{"Lolos Filter Kata, PII & Rate Limit?"}
    MODCHK -- "Tidak" --> MODWARN["Dialog Lembut\n(Edit Tulisan / Simpan Privat)"]
    MODWARN -->|"Edit"| COMP
    MODWARN -->|"Simpan Privat"| SAVED
    MODCHK -- "Ya" --> SAVED
    VISCHK -- "Tidak (Private)" --> SAVED
    SAVED --> TODAY

    WALL -->|"Ketuk Menu Titik Tiga"| REPORT["ReportBottomSheet\n(Instant Local Hide + Kirim Laporan)"]
    HIST -->|"Ketuk Entri"| DETAIL["ReflectionDetailScreen\n(Lihat Detail / Hapus Entri)"]
    HIST -->|"Ketuk Pengaturan"| SET["SettingsScreen\n(Pengingat, Disclaimer, Privasi)"]

    TODAY -.->|"Ikon Bantuan Krisis"| CRISISPAGE
    WALL -.->|"Ikon Bantuan Krisis"| CRISISPAGE
    SET -.->|"Menu Bantuan Krisis"| CRISISPAGE
```

---

## 3. Sequence Diagrams

### 3.1 Alur Submit Refleksi Anonim, Moderasi & Update Garden

Diagram ini mencakup pemeriksaan kata kunci krisis, moderasi kata/PII untuk publikasi Wall, penyimpanan transaksional `reflections` + pembaruan `gardens` (*gentle streak*), serta penggunaan `client_request_id` untuk *idempotency*.

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Anonim
    participant App as Flutter App
    participant API as Backend API
    participant Mod as Moderation & Crisis Guard
    participant DB as Database (PostgreSQL/MySQL)

    User->>App: Tulis refleksi, pilih mood & visibility, ketuk "Simpan"
    App->>App: Validasi trim (1..400 char) & simpan pending_draft lokal
    App->>API: POST /api/v1/reflections (JWT, Idempotency-Key, payload)

    API->>DB: Cek client_request_id (Idempotency check)
    alt Permintaan duplikat sudah pernah diproses
        DB-->>API: Kembalikan hasil refleksi & garden sebelumnya
        API-->>App: 200 OK (existing result)
    else Permintaan baru
        API->>Mod: evaluateText(content, visibility)
        Mod->>Mod: Cek Crisis Keywords (self-harm/suicide)
        alt Kata kunci krisis terdeteksi & visibility == public_anonymous
            Mod-->>API: BLOCKED_CRISIS (trigger_crisis_modal=true)
            API-->>App: 422 Unprocessable Entity (code: CRISIS_WALL_BLOCKED)
            App->>User: Tampilkan CrisisSupportModal + opsi Simpan Privat / Bantuan Krisis
        else Tidak krisis Wall
            opt visibility == public_anonymous
                Mod->>Mod: Cek Blocklist Kata Kasar/SARA & Regex PII
                API->>DB: Cek Rate Limit (posting Wall 24 jam <= 2)
            end
            alt Melanggar Filter Kata/PII atau Rate Limit
                API-->>App: 422 (MODERATION_REJECTED) / 429 (WALL_RATE_LIMIT)
                App->>User: Tampilkan dialog lembut (Edit Tulisan / Simpan sebagai Privat)
            else Lolos Validasi (atau Private + Crisis Hint)
                API->>DB: BEGIN TRANSACTION
                API->>DB: INSERT INTO reflections (...)
                API->>DB: SELECT & UPDATE gardens (jika last_reflection_date != today: +1 hari, stage, health=healthy)
                API->>DB: COMMIT TRANSACTION
                DB-->>API: reflection + updated garden + crisis_flag
                API-->>App: 201 Created (reflection, garden, show_crisis_support)
                App->>App: Hapus pending_draft, update cache Riwayat & Garden
                alt show_crisis_support == true (Private)
                    App->>User: Tampilkan CrisisSupportModal empatik (data tersimpan aman)
                else Normal
                    App->>User: Tampilkan konfirmasi selesai & animasi kebun segar/tumbuh
                end
            end
        end
    end
```

### 3.2 Alur Pemberian Reaksi Empati & Evaluasi/Pemulihan Garden State

Diagram ini menjelaskan dua interaksi inti harian: (1) *toggle* reaksi empati terarah di Wall of Empathy dengan *Optimistic UI* dan *rollback* aman, serta (2) evaluasi *lazy* status tanaman (`healthy` vs `wilted` tanpa reset) saat membuka tab Mindfulness Garden.

```mermaid
sequenceDiagram
    autonumber
    actor User as Pengguna Anonim
    participant App as Flutter App
    participant API as Backend API
    participant DB as Database (PostgreSQL/MySQL)

    rect rgb(235, 245, 238)
        note over User,DB: Bagian A — Pemberian / Pembatalan Reaksi Empati (Wall of Empathy)
        User->>App: Ketuk reaksi ("Aku juga ngerasain" / "Semangat ya" / "Peluk virtual")
        App->>App: Optimistic UI: ubah state tombol lokal (selected / unselected)
        alt Menambahkan reaksi
            App->>API: PUT /api/v1/wall/{reflectionId}/reactions/{type} (JWT)
            API->>DB: Cek reflection active & public_anonymous
            alt Postingan sudah dihapus atau disembunyikan
                DB-->>API: Not found / hidden
                API-->>App: 404 Not Found
                App->>App: Rollback UI & hapus kartu dari feed lokal
            else Postingan aktif
                API->>DB: INSERT INTO empathy_reactions (...) ON CONFLICT DO NOTHING
                DB-->>API: OK
                API-->>App: 200 OK (active: true)
            end
        else Membatalkan reaksi (toggle off)
            App->>API: DELETE /api/v1/wall/{reflectionId}/reactions/{type} (JWT)
            API->>DB: DELETE FROM empathy_reactions WHERE reflection_id & user_id & type
            DB-->>API: OK
            API-->>App: 204 No Content
        end
    end

    rect rgb(242, 246, 252)
        note over User,DB: Bagian B — Evaluasi Gentle Streak saat Buka Tab Mindfulness Garden
        User->>App: Buka Tab Garden (tanggal lokal: local_date)
        App->>API: GET /api/v1/garden/me?local_date=YYYY-MM-DD (JWT)
        API->>DB: SELECT * FROM gardens WHERE user_id = requester_id
        API->>API: Hitung delta = local_date - last_reflection_date
        alt total_active_days > 0 AND delta >= 2 AND health_status == healthy
            API->>DB: UPDATE gardens SET health_status = 'wilted' (total_active_days & growth_stage TETAP)
            DB-->>API: garden (health_status: wilted)
        else Masih dalam masa tenggang / sudah healthy atau wilted
            DB-->>API: garden (state saat ini)
        end
        API-->>App: 200 OK (total_active_days, growth_stage, health_status, recovery_hint)
        App->>App: Simpan cache garden lokal
        App->>User: Render visual tanaman (Segar atau Layu + CTA pemulihan lembut)
    end
```

---

## 4. Rancangan Database / Entity Relationship Diagram (ERD)

Seluruh 7 entitas dirancang **Zero-PII** (`users` tidak menyimpan nama asli, email, nomor HP, atau lokasi) dan mendukung kebutuhan moderasi, *idempotency*, serta *gentle streak*.

### 4.1 Diagram ERD

```mermaid
erDiagram
    users ||--|| gardens : "memiliki 1:1"
    users ||--o{ reflections : "menulis"
    prompts ||--o{ reflections : "menjadi pemicu"
    reflections ||--o{ empathy_reactions : "menerima"
    users ||--o{ empathy_reactions : "memberikan"
    reflections ||--o{ reports : "dilaporkan pada"
    users ||--o{ reports : "melaporkan"

    users {
        uuid id PK "Identitas anonim (anon_user_id)"
        varchar alias_name "Alias botani acak (maks 32)"
        varchar avatar_seed "Seed ilustrasi avatar botani"
        timestamp accepted_disclaimer_at "Waktu persetujuan disclaimer"
        timestamp created_at
        timestamp last_active_at
    }

    prompts {
        uuid id PK
        date date_key UK "Tanggal aktif YYYY-MM-DD"
        text prompt_text "Pertanyaan refleksi singkat"
        varchar category "Kategori: gratitude, stress, growth, calm"
        boolean is_active
        timestamp created_at
    }

    reflections {
        uuid id PK
        uuid user_id FK "Pemilik refleksi (tidak diekspos di Wall)"
        uuid prompt_id FK "Referensi prompts"
        uuid client_request_id UK "Idempotency key dari Flutter"
        text content "Teks refleksi (1..400 char)"
        varchar mood_tag "Nullable: tired, calm, anxious, grateful, mixed"
        varchar visibility "private atau public_anonymous"
        varchar moderation_status "active, hidden_under_review, deleted"
        int report_count "Default 0; auto-hide jika >= 3"
        date reflection_date "Tanggal lokal perangkat YYYY-MM-DD"
        timestamp created_at
    }

    empathy_reactions {
        uuid id PK
        uuid reflection_id FK
        uuid user_id FK
        varchar reaction_type "relate, cheer, hug"
        timestamp created_at
    }

    gardens {
        uuid user_id PK,FK "1:1 dengan users.id"
        int total_active_days "Akumulasi hari refleksi (tidak pernah reset ke 0)"
        smallint growth_stage "1=Benih, 2=Tunas, 3=Kuncup, 4=Mekar"
        varchar health_status "healthy atau wilted"
        date last_reflection_date "Tanggal lokal refleksi terakhir"
        timestamp updated_at
    }

    reports {
        uuid id PK
        uuid reflection_id FK
        uuid reporter_user_id FK
        varchar reason "hate_or_profanity, pii_or_spam, triggering_or_harmful, other"
        timestamp created_at
    }

    crisis_resources {
        uuid id PK
        varchar title "Nama layanan (mis. Layanan Darurat 112)"
        varchar category "emergency, hotline, directory, grounding"
        varchar contact_type "phone, whatsapp, web, guide"
        varchar contact_value "Nomor / URL / ringkasan langkah"
        text description "Penjelasan singkat non-medis"
        int display_order
        boolean is_active
        timestamp updated_at
    }
```

### 4.2 Index & Constraint Kritis

| Tabel | Index / Constraint | Tujuan |
| :--- | :--- | :--- |
| `reflections` | `UNIQUE (client_request_id)` | Mencegah duplikasi refleksi & kenaikan kebun saat retry jaringan. |
| `reflections` | `INDEX (user_id, created_at DESC)` | Mempercepat query Riwayat pengguna (≤ 2 detik, `NFR-01`). |
| `reflections` | `INDEX (visibility, moderation_status, created_at DESC)` | Mempercepat query feed Wall of Empathy hanya untuk entri `public_anonymous` + `active`. |
| `empathy_reactions` | `UNIQUE (reflection_id, user_id, reaction_type)` | Memastikan maksimal 1 reaksi per jenis per pengguna per postingan (`FR-12`). |
| `reports` | `UNIQUE (reflection_id, reporter_user_id)` | Mencegah 1 pengguna memicu *auto-hide* sendirian lewat spam report (`FR-17`, `FR-18`). |
| `prompts` | `UNIQUE (date_key)` | Menjamin tepat 1 *Daily Prompt* aktif per tanggal (`FR-04`). |

---

## 5. Kontrak REST API Utama

**Base URL:** `https://api.stillness.app/api/v1` (atau URL server deployment tim)
**Format:** `Content-Type: application/json` · **Auth:** `Authorization: Bearer <access_token>` (kecuali endpoint publik).

### 5.1 Format Error Standar
Seluruh respons gagal (`4xx`/`5xx`) menggunakan struktur seragam agar mudah ditangani oleh lapisan data Flutter:

```json
{
  "error": {
    "code": "MODERATION_REJECTED",
    "message": "Beberapa kata kurang sesuai untuk Wall of Empathy. Kamu bisa mengeditnya atau menyimpannya di Private Journal.",
    "details": {
      "category": "pii_detected",
      "can_save_private": true
    }
  }
}
```

### 5.2 Daftar Endpoint Utama

| Fitur | Method & Path | Payload Request Ringkas | Payload Response Ringkas | Status Code |
| :--- | :--- | :--- | :--- | :--- |
| **Buat Sesi Anonim** *(FR-01, FR-02)* | `POST /auth/anonymous` | `{ "accepted_disclaimer": true, "disclaimer_version": "1.0" }` | `{ "user": { "id", "alias_name", "avatar_seed" }, "access_token", "refresh_token", "garden": { ... } }` | `201`, `400` |
| **Refresh Token** *(FR-03)* | `POST /auth/refresh` | `{ "refresh_token": "..." }` | `{ "access_token", "refresh_token" }` | `200`, `401` |
| **Ambil Daily Prompt** *(FR-04)* | `GET /prompts/today?local_date=YYYY-MM-DD` | *(Header JWT)* | `{ "prompt": { "id", "date_key", "prompt_text", "category" }, "has_reflected_today": false, "today_reflection_preview": null }` | `200`, `401` |
| **Submit Refleksi** *(FR-07, FR-13, FR-16, FR-20)* | `POST /reflections` | Header: `Idempotency-Key: <uuid>`<br>Body: `{ "prompt_id", "content", "mood_tag": "tired", "visibility": "private", "local_date": "2026-12-30" }` | `{ "reflection": { "id", "visibility", "created_at" }, "garden": { "total_active_days", "growth_stage", "health_status", "recovered": false }, "show_crisis_support": false }` | `201`, `200` *(idempotent)*, `400`, `422` *(moderasi/krisis)*, `429` *(rate limit Wall)* |
| **Riwayat Refleksi** *(FR-08, FR-09)* | `GET /reflections/me?visibility=all&cursor=&limit=20` | *(Header JWT)* | `{ "items": [ { "id", "prompt_text", "content", "mood_tag", "visibility", "reaction_summary": { "relate": 2, "cheer": 1, "hug": 3 }, "created_at" } ], "next_cursor": "..." }` | `200`, `401` |
| **Hapus Refleksi** *(FR-10)* | `DELETE /reflections/{id}` | *(Header JWT)* | *(Empty body)* | `204`, `403`, `404` |
| **Feed Wall of Empathy** *(FR-11)* | `GET /wall?cursor=&limit=20` | *(Header JWT)* | `{ "items": [ { "id", "alias_name", "avatar_seed", "prompt_text", "content", "mood_tag", "my_reactions": ["hug"], "created_at" } ], "next_cursor": "..." }` *(tanpa `user_id`)* | `200`, `401` |
| **Beri Reaksi Empati** *(FR-12)* | `PUT /wall/{id}/reactions/{type}` | Path `type`: `relate` \| `cheer` \| `hug` | `{ "reflection_id", "reaction_type", "active": true }` | `200`, `400`, `404`, `429` |
| **Batal Reaksi Empati** *(FR-12)* | `DELETE /wall/{id}/reactions/{type}` | Path `type`: `relate` \| `cheer` \| `hug` | *(Empty body)* | `204`, `404` |
| **Laporkan Postingan** *(FR-17, FR-18)* | `POST /wall/{id}/reports` | `{ "reason": "hate_or_profanity" }` | `{ "reported": true, "hidden_globally": false }` | `201`, `200` *(sudah pernah)*, `400`, `404`, `429` |
| **Status Garden** *(FR-14, FR-15)* | `GET /garden/me?local_date=YYYY-MM-DD` | *(Header JWT)* | `{ "total_active_days": 5, "growth_stage": 2, "health_status": "wilted", "last_reflection_date": "2026-12-27", "recovery_hint": "..." }` | `200`, `401` |
| **Sinkronisasi Crisis Resources** *(FR-19)* | `GET /crisis-resources` | *(Publik, opsional `If-None-Match`)* | `{ "version": "2026.12", "items": [ { "id", "title", "category", "contact_type", "contact_value", "description" } ] }` | `200`, `304` |

---

## 6. Arsitektur Flutter, State Management & Strategi Caching

### 6.1 Struktur Folder Flutter (Feature-First Ringan)

Struktur berikut memisahkan UI, logika state, dan akses data secara jelas agar anggota tim dapat mengerjakan fitur secara paralel tanpa sering mengalami *merge conflict*:

```text
lib/
├── core/
│   ├── constants/        # Tema tenang, warna WCAG AA, daftar fallback prompt
│   ├── network/          # Dio HTTP client, JWT interceptor, refresh & error mapper
│   ├── security/         # SecureStorage wrapper, pre-check PII & crisis keywords
│   └── storage/          # Hive/SQLite cache boxes & offline bundled JSON loader
├── features/
│   ├── onboarding/       # presentation/, providers/, data/
│   ├── daily_prompt/     # TodayScreen, ReflectionComposer, draft & submit notifier
│   ├── wall/             # WallScreen, Reaction optimistic notifier, ReportSheet
│   ├── garden/           # GardenScreen, GentleStreak evaluator, animasi tanaman
│   ├── history/          # HistoryScreen, DetailScreen, SettingsScreen
│   └── crisis_support/   # CrisisSupportScreen (offline-ready), CrisisModal
└── main.dart
```

### 6.2 Strategi State Management
- **Rekomendasi Utama:** **Flutter Riverpod (`AsyncNotifier` / `Notifier`)** bersama `Dio` untuk HTTP client. *(Alternatif ekuivalen bila tim lebih familier: **flutter_bloc / Cubit** dengan pola Repository yang sama).*
- **Pemisahan State:**
  - `authSessionProvider`: mengelola token anonim, profil alias, dan status persetujuan disclaimer.
  - `todayPromptProvider`: memuat *Daily Prompt* hari ini + status sudah refleksi + *auto-save* draf input lokal.
  - `wallFeedProvider`: mengelola paginasi *cursor*, *optimistic toggle* untuk 3 reaksi empati (dengan *rollback* bila request gagal), dan penyaringan instan terhadap `hiddenReflectionIds`.
  - `gardenProvider`: menyimpan state kebun terkini, diperbarui langsung dari respons `POST /reflections` tanpa perlu *round-trip* tambahan.
  - `historyProvider`: daftar riwayat berpaginasi dengan sinkronisasi *cache-first* lalu *network refresh*.

### 6.3 Matriks Caching & Offline Persistence

| Jenis Data | Penyimpanan Lokal | Kebijakan Cache & Sinkronisasi |
| :--- | :--- | :--- |
| **Access/Refresh Token & `anon_user_id`** | `flutter_secure_storage` (Android Keystore / iOS Keychain) | Wajib terenkripsi (`NFR-04`). Diperbarui otomatis via Dio Auth Interceptor saat menerima `401`. |
| **Crisis Support (`crisis_resources`)** | Bundled asset `assets/data/crisis_resources.json` + override cache `Hive` | **Offline-First (100% tersedia tanpa internet).** Saat *online*, aplikasi melakukan *background fetch* dengan `ETag` (`304 Not Modified`) bila ada pembaruan nomor/tautan. |
| **Daily Prompt Fallback** | `Hive` / bundled 30 prompt awal | **Network-First with Local Fallback:** ambil `/prompts/today` saat *online*; jika gagal/offline, pilih prompt deterministik berdasarkan `date_key` dari *cache* lokal. |
| **Draf Refleksi (`pending_draft`)** | `Hive` (tersimpan per `date_key` + `client_request_id`) | Disimpan otomatis tiap jeda ketik (debounce 500 ms) dan saat submit gagal/timeout. Dihapus otomatis setelah server merespons `201/200`. |
| **Riwayat Refleksi & Garden State** | `Hive` / `SharedPreferences` | **Stale-While-Revalidate:** tampilkan cache lokal segera saat buka tab (latensi < 300 ms), lalu segarkan diam-diam dari API saat *online*. |
| **Hidden / Reported Wall IDs** | `Hive` (`Set<String>`) | Ditulis seketika sebelum request report selesai (*instant local hide*, `FR-17`) agar kartu tidak pernah muncul kembali bagi pelapor. |

### 6.4 Pembagian Tugas Praktis Tim Tubes (Contoh Tim 4 Orang)
1. **Dev Mobile 1 (Core & Refleksi):** Setup proyek Flutter, `Dio` + `SecureStorage`, Onboarding/Anon Auth, `TodayScreen`, `ReflectionComposer`, dan draf *offline*.
2. **Dev Mobile 2 (Komunitas, Garden & Safety):** `WallScreen` + *optimistic reactions*, `ReportBottomSheet`, `GardenScreen` + animasi 4 tahap & state layu, `HistoryScreen`, dan `CrisisSupportScreen`.
3. **Dev Backend:** Implementasi 7 tabel database, endpoint REST API, JWT anonim, *Moderation & Crisis Guard*, *Rate Limiter*, transaksi `reflections + gardens`, dan *auto-hide* laporan.
4. **UI/UX & QA:** Desain 4 tab + aset ilustrasi tanaman, kurasi 30 *Daily Prompts* & daftar kata moderasi/krisis, serta pengujian *end-to-end* berdasarkan seluruh AC PRD & Traceability Matrix SRS.
