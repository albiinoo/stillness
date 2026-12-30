# Rencana Setup Repository & Git Workflow: Stillness

Dokumen ini menjadi panduan standar setup repository, strategi branching, aturan Pull Request, Conventional Commits, dan urutan commit per milestone untuk proyek kelompok Tugas Besar **Stillness**.

---

## 1. Pilihan Struktur Repository: Monorepo vs Multi-Repo

### Rekomendasi: **Monorepo (1 Repository Git)**
Untuk tim mahasiswa (3–5 orang) dalam durasi 1 semester kuliah, **Monorepo** (`docs/`, `mobile/`, `backend/` dalam satu repo) jauh lebih efektif dibandingkan Multi-Repo:
- **Satu sumber kebenaran (*Single Source of Truth*):** Dokumentasi (`PRD`, `SRS`, `SDD`, `UI_UX_SPEC`), aplikasi Flutter (`mobile/`), dan backend (`backend/`) selalu sinkron dalam satu histori commit & satu tautan pengumpulan Tubes.
- **Perubahan lintas-layer lebih mudah:** Perubahan kontrak REST API dapat direview bersama antara dev Flutter dan Backend.
- **Kapan memilih Multi-Repo?** Hanya jika mata kuliah mengharuskan deploy backend di repositori terpisah (mis. CI/CD otomatis ke server kampus) atau tim backend berasal dari kelas berbeda. Jika memakai **Firebase (BaaS)**, cukup gunakan folder `backend/firebase/` untuk `firestore.rules`, `firestore.indexes.json`, dan `functions/`.

---

## 2. Strategi Branching & Workflow Tim

Proyek menggunakan variasi ringan **Git Flow** yang praktis untuk sprint Tugas Besar:

```text
main       ●───────────────────────────●────────────────────●  (Rilis Stabil / Demo UTS-UAS)
            \                         /                    /
develop      ●───●───────●───────●───●───────●───────●────●    (Integrasi Harian Tim)
                  \     / \     /             \     /
feat/auth-anon     ●───●   \   /               \   /
feat/daily-prompt           ●─●                 \ /
fix/wall-offline                                 ●
```

### Peran Setiap Branch
| Branch | Sifat | Aturan |
| :--- | :--- | :--- |
| **`main`** | *Protected* (Rilis/Demo) | Selalu dalam kondisi *buildable* & siap demo dosen. Hanya menerima *merge* dari `develop` atau `hotfix/*` melalui PR. |
| **`develop`** | *Protected* (Integrasi) | Branch kerja utama integrasi fitur selesai. Semua branch `feat/*` dan `fix/*` dibuat dari dan di-*merge* kembali ke `develop`. |
| **`feat/<scope>`** | Sementara | Untuk fitur baru sesuai modul (mis. `feat/auth-anonymous`, `feat/daily-prompt`, `feat/wall-of-empathy`, `feat/mindfulness-garden`). |
| **`fix/<scope>`** | Sementara | Untuk perbaikan bug non-kritis di `develop` (mis. `fix/keyboard-overlap`, `fix/offline-draft-sync`). |
| **`docs/<scope>`** | Sementara | Untuk pembaruan dokumentasi Tubes (mis. `docs/update-sdd-api`). |
| **`hotfix/<scope>`** | Darurat | Dibuat dari `main` bila ada bug kritis menjelang demo, lalu di-*merge* ke `main` **dan** `develop`. |

### Aturan Pull Request (PR) & Branch Protection (GitHub Settings)
Aktifkan pada **Settings → Branches → Branch protection rules** untuk `main` dan `develop`:
1. **Require a pull request before merging** (minimal **1 approval** dari rekan tim).
2. **Require status checks to pass** (opsional: GitHub Actions `flutter analyze` & `flutter test`).
3. **Gunakan Squash and Merge** dari `feat/*` → `develop` agar histori `develop` bersih (1 fitur = 1 commit rapi), dan **Create a Merge Commit** dari `develop` → `main` saat rilis milestone/demo.
4. **Hapus branch fitur** secara otomatis setelah PR di-*merge* (*Automatically delete head branches*).

### Standar Conventional Commits
Format wajib: `<type>(<scope>): <deskripsi singkat imperative huruf kecil>`

- **Type:** `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`
- **Scope umum Stillness:** `repo`, `docs`, `theme`, `auth`, `onboarding`, `prompt`, `wall`, `garden`, `journal`, `moderation`, `crisis`, `backend`
- **Contoh benar:**
  - `chore(repo): initialize monorepo structure, gitignore, readme, and pr template`
  - `feat(auth): implement anonymous session setup and secure token persistence`
  - `feat(prompt): add daily prompt cards A-D, auto-draft hive cache, and wall toggle`
  - `fix(wall): enforce 48dp touch target on report menu and empathy chips`

---

## 3. Perintah Setup Repository Git (Siap Jalankan)

### A. Inisialisasi Pertama Kali oleh Team Lead (PowerShell — Windows)
Jalankan di root folder proyek `c:\Kuliah\Semester 5\Mobile Programing\Stillness`:

```powershell
# 1. Inisialisasi git dengan default branch main
git init -b main

# 2. Pastikan identitas git lokal sudah benar
git config user.name "Nama Lead"
git config user.email "email@kampus.ac.id"

# 3. Buat commit awal Milestone 0 (docs + repo boilerplate)
git add .gitignore README.md .github/PULL_REQUEST_TEMPLATE.md docs/
git commit -m "chore(repo): initialize stillness monorepo with docs and team templates"

# 4. Buat branch develop sebagai branch integrasi
git checkout -b develop

# 5. Hubungkan ke repository GitHub tim & push kedua branch utama
git remote add origin https://github.com/<ORG_ATAU_USER>/stillness.git
git push -u origin main
git push -u origin develop
```

### B. Setup Proyek Flutter di `mobile/` (Milestone 0 — Oleh Lead Mobile)
```powershell
git checkout develop
git checkout -b chore/flutter-init

# Buat proyek Flutter baru di folder mobile/
flutter create --org id.ac.stillness --project-name stillness mobile

# Buat kerangka folder Feature-First
New-Item -ItemType Directory -Force `
  mobile/assets/data, `
  mobile/assets/illustrations, `
  mobile/lib/core/theme, `
  mobile/lib/core/network, `
  mobile/lib/core/security, `
  mobile/lib/core/storage, `
  mobile/lib/core/widgets, `
  mobile/lib/features/onboarding, `
  mobile/lib/features/daily_prompt, `
  mobile/lib/features/wall, `
  mobile/lib/features/garden, `
  mobile/lib/features/journal, `
  mobile/lib/features/profile_crisis

git add mobile/
git commit -m "chore(mobile): bootstrap flutter app with feature-first folder structure"
git push -u origin chore/flutter-init
# -> Buat Pull Request ke develop!
```

### C. Alur Kerja Harian Anggota Tim
```powershell
# Selalu sinkronkan develop terbaru sebelum mulai fitur
git checkout develop
git pull origin develop

# Buat branch fitur
git checkout -b feat/daily-prompt

# ... coding & testing ...
git add .
git commit -m "feat(prompt): add daily prompt card and auto-draft persistence"
git push -u origin feat/daily-prompt
# -> Buka GitHub, isi Pull Request Template, dan tag 1 reviewer
```

---

## 4. Urutan Commit Awal & Roadmap Milestone

Gunakan urutan ini agar setiap fitur dibangun di atas fondasi yang stabil dan siap didemokan secara bertahap:

| Milestone | Branch | Urutan Commit (Conventional Commits) | Output Teruji |
| :---: | :--- | :--- | :--- |
| **M0 — Repo & Design System** | `main` → `develop`<br>`chore/flutter-init`<br>`feat/core-theme` | 1. `chore(repo): initialize stillness monorepo with docs and team templates`<br>2. `chore(mobile): bootstrap flutter app with feature-first folder structure`<br>3. `feat(theme): implement calm blue theme tokens, typography, and 48dp core widgets`<br>4. `feat(crisis): bundle offline crisis_resources.json and CrisisBottomSheet` | App jalan di emulator, tema Calm Blue aktif, Crisis Support 100% *offline-ready* sejak hari pertama. |
| **M1 — Auth Anonim & Onboarding** | `feat/auth-anonymous` | 5. `feat(auth): implement anonymous token storage with flutter_secure_storage`<br>6. `feat(onboarding): build splash and 1-step anonymous setup with topics and content warning`<br>7. `test(auth): add unit tests for persistent anonymous session and zero-pii model` | Pengguna baru bisa masuk anonim < 15 detik & sesi bertahan saat restart (`FR-01`–`FR-03`). |
| **M2 — Daily Prompt & Auto-Draft** | `feat/daily-prompt` | 8. `feat(prompt): add daily prompt card with A-D options and progress indicator`<br>9. `feat(prompt): implement hive auto-draft, offline queue, and keyboard sticky toolbar`<br>10. `feat(prompt): add private vs wall toggle, moderation pre-check, and saved feedback` | Micro-journaling lengkap dengan *auto-draft*, isolasi privat, dan *sticky 48dp bar* (`FR-04`–`FR-08`). |
| **M3 — Wall of Empathy & Moderasi** | `feat/wall-of-empathy`<br>`feat/report-moderation` | 11. `feat(wall): build topic filter pills, calm banner, and anonymous reflection feed`<br>12. `feat(wall): add 48dp empathy chips with optimistic ui and 3.5s undo snackbar`<br>13. `feat(moderation): implement report bottom sheet, instant local hide, and auto-hide api` | Feed anonim aman tanpa komentar bebas, 3 reaksi empati + Undo, dan Report 3x auto-hide (`FR-11`, `FR-12`, `FR-16`–`FR-18`). |
| **M4 — Mindfulness Garden & Journal** | `feat/mindfulness-garden`<br>`feat/journal-insight` | 14. `feat(garden): build weekly consistency bar chart, tunas harapan svg, and 7-day strip`<br>15. `feat(garden): implement gentle streak wilt/recovery logic and care bottom sheet`<br>16. `feat(journal): build reflection history, topic summary, detail privacy toggle, and delete`<br>17. `test(mvp): add acceptance tests for gentle recovery, private isolation, and crisis guard` | Seluruh 6 alur MVP lengkap, lulus QA Acceptance Criteria PRD/SRS, siap merge `develop` → `main` untuk rilis/demo (`v1.0.0`). |
