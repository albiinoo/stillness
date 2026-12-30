# Stillness

> Aplikasi mobile refleksi harian (*micro-journaling*), *Wall of Empathy* anonim, dan *Mindfulness Garden* dengan *gentle streak* untuk mahasiswa & dewasa muda.

> **Disclaimer Non-Medis:** Stillness adalah aplikasi *self-reflection* dan *peer-empathy* ringan, **bukan** layanan diagnosis, konseling klinis, atau pengganti tenaga kesehatan mental profesional.

---

## Dokumentasi & Desain

| Dokumen / Aset | Deskripsi | Lokasi |
| :--- | :--- | :--- |
| **PRD** | Visi produk, persona, scope MVP vs Phase 2, user stories & AC, metrik & risiko etika | [docs/PRD.md](./docs/PRD.md) |
| **SRS** | 21 Functional Requirements (`FR-01`–`FR-21`), 7 NFR, aturan validasi, error/offline, traceability matrix | [docs/SRS.md](./docs/SRS.md) |
| **SDD** | Arsitektur sistem, User/Screen Flow, Sequence Diagrams, ERD 7 entitas, kontrak REST API, caching Flutter | [docs/SDD.md](./docs/SDD.md) |
| **UI/UX Spec** | Calm Blue Design System tokens (`#F6F8FA` / `#EDF2F6` / `#1E2E3E`), 14 layar MVP, prototype & handoff | [docs/UI_UX_SPEC.md](./docs/UI_UX_SPEC.md) |
| **Seamlessness Audit** | Audit ergonomi 48dp, *auto-draft*, *offline queue*, adaptive layout, dan micro-interactions | [docs/SEAMLESSNESS_AUDIT.md](./docs/SEAMLESSNESS_AUDIT.md) |
| **Git Workflow** | Strategi branching, aturan PR, Conventional Commits, dan urutan milestone commit | [docs/GIT_WORKFLOW.md](./docs/GIT_WORKFLOW.md) |
| **Figma (Calm Blue)** | Foundations, Components Library, 14 Hi-Fi Screens, & Flow Handoff | [Stillness — Calm Blue UI/UX](https://www.figma.com/design/dNgZ6fzmnLwywBXeMavQhw) |

---

## Struktur Direktori (Monorepo)

Proyek ini menggunakan **Monorepo** (1 repositori Git untuk `docs/`, `mobile/`, dan `backend/`) agar sinkronisasi kontrak API, dokumentasi Tubes, dan penilaian dosen lebih ringkas.

```text
Stillness/
├── .github/
│   └── PULL_REQUEST_TEMPLATE.md   # Template PR standar tim
├── .gitignore                     # Aturan ignore Flutter, Dart, IDE, Backend & secrets
├── README.md                      # Panduan setup & pembagian modul
├── docs/                          # Dokumentasi rekayasa perangkat lunak Tubes
│   ├── PRD.md
│   ├── SRS.md
│   ├── SDD.md
│   ├── UI_UX_SPEC.md
│   ├── SEAMLESSNESS_AUDIT.md
│   └── GIT_WORKFLOW.md
├── mobile/                        # Aplikasi Flutter (Feature-First Architecture)
│   ├── assets/
│   │   ├── data/                  # crisis_resources.json (offline-ready) & fallback prompts
│   │   └── illustrations/         # Aset SVG botani Calm Blue
│   ├── lib/
│   │   ├── core/
│   │   │   ├── theme/             # Calm Blue ThemeData, color tokens, Plus Jakarta Sans
│   │   │   ├── network/           # Dio client, JWT interceptor, Idempotency-Key
│   │   │   ├── security/          # flutter_secure_storage, pre-check PII & crisis keywords
│   │   │   ├── storage/           # Hive cache (pending_draft, hiddenIds, garden cache)
│   │   │   └── widgets/           # Button (52dp), IconButton48, GentleSnackbar, AutoDraftBadge
│   │   ├── features/
│   │   │   ├── onboarding/        # Splash, anon nickname/avatar, topik, content warning
│   │   │   ├── daily_prompt/      # Daily Prompt A/B/C/D + teks, auto-draft, keyboard bar
│   │   │   ├── wall/              # Wall of Empathy, FilterPill, EmpathyChip, ReportSheet
│   │   │   ├── garden/            # Weekly Consistency chart, Tunas Harapan, Gentle Recovery
│   │   │   ├── journal/           # Riwayat, ringkasan topik/mood, Detail (ubah privasi/hapus)
│   │   │   └── profile_crisis/    # Pengaturan privasi, Disclaimer, CrisisBottomSheet offline
│   │   └── main.dart
│   ├── test/                      # Unit & widget test (FR/AC & negative tests)
│   └── pubspec.yaml
└── backend/                       # REST API / Firebase Functions (opsional jika non-BaaS)
    ├── src/
    │   ├── modules/               # auth, prompts, reflections, wall, garden, reports, crisis
    │   ├── middleware/            # Anonymous JWT verifier, rate limiter, moderation guard
    │   └── db/                    # Migrasi SQL & seed 30 daily prompts + crisis_resources
    ├── .env.example
    └── README.md
```

---

## Prasyarat & Cara Setup Lokal

### 1. Prasyarat
- **Git** ≥ 2.40
- **Flutter SDK** ≥ 3.24 (Channel `stable`) & Dart SDK bawaan
- **Android Studio** (Android SDK API 26–35) atau **Xcode** (iOS 14.0+)
- **VS Code** / Android Studio dengan ekstensi Flutter & Dart
- *(Jika memakai REST API)* **Node.js 20 LTS** / **Python 3.11+** + **PostgreSQL 15+** (atau **Firebase CLI** jika memakai Firebase)

### 2. Menjalankan Aplikasi Mobile (`mobile/`)
```bash
# 1. Clone repository & pindah ke branch develop
git clone <URL_REPO_GITHUB>
cd Stillness
git checkout develop

# 2. Masuk ke folder Flutter & install dependensi
cd mobile
flutter pub get

# 3. Salin konfigurasi environment lokal (jangan commit .env!)
cp .env.example .env

# 4. Jalankan generator kode (jika pakai Riverpod/Freezed)
dart run build_runner build --delete-conflicting-outputs

# 5. Cek perangkat & jalankan aplikasi
flutter devices
flutter run
```

### 3. Menjalankan Pengujian & Analisis Kualitas
```bash
cd mobile
flutter analyze
flutter test
```

---

## Pembagian Modul Tim (Rekomendasi 4 Orang)

| Anggota / Role | Modul Utama (`mobile/` & `backend/`) | Branch Contoh |
| :--- | :--- | :--- |
| **Lead / Mobile Core** | `core/` (Theme Calm Blue, Dio, SecureStorage, Hive), `features/onboarding`, `features/daily_prompt` | `feat/core-theme-network`, `feat/auth-anonymous`, `feat/daily-prompt` |
| **Mobile Community & Safety** | `features/wall` (Feed, FilterPill, EmpathyChip, ReportSheet), `features/profile_crisis` (CrisisBottomSheet offline) | `feat/wall-of-empathy`, `feat/report-moderation`, `feat/crisis-support` |
| **Mobile Garden & Journal** | `features/garden` (Weekly Chart, Plant stage, Gentle Recovery, CareSheet), `features/journal` (History & Detail) | `feat/mindfulness-garden`, `feat/journal-insight` |
| **Backend & QA** | `backend/` (7 tabel ERD, REST API / Firestore Rules, Moderation & Crisis Guard, Auto-Hide ≥ 3), QA test checklist | `feat/backend-schema`, `feat/backend-moderation`, `test/e2e-acceptance` |

---

## Alur Kerja Git Singkat

1. **Jangan pernah commit langsung ke `main` atau `develop`.**
2. Selalu buat branch baru dari `develop`: `feat/<nama-fitur>` atau `fix/<nama-bug>`.
3. Gunakan format **Conventional Commits** (`feat(prompt): ...`, `fix(wall): ...`, `docs(sdd): ...`).
4. Ajukan **Pull Request** ke `develop` menggunakan template PR bawaan dan wajib disetujui minimal **1 reviewer** sebelum *merge*.

Detail lengkap strategi branching, aturan PR, dan urutan commit per milestone tersedia di [docs/GIT_WORKFLOW.md](./docs/GIT_WORKFLOW.md).
