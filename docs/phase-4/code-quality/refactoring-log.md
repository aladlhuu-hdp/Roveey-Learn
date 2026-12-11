# Log Refactoring & Perapian Struktur Kode RooveyLearn (Task P4.02)

- **Proyek**: RooveyLearn (`rooveylearn` v0.1.0+1)
- **Fase / Task**: Phase 4 / P4.02 Refactoring Kode & Perapian Struktur
- **PIC**: Saimon (Code Quality & Refactoring)
- **Acuan Audit**: `docs/phase-4/code-quality/code-quality-report.md` (Temuan Prioritas High & Medium)
- **Pendekatan Eksekusi**: Refactoring struktural murni (Opsi A) tanpa mengubah tampilan visual UI, salinan teks (copywriting), kontrak API publik yang diuji di `test/`, maupun alur bisnis aplikasi.

---

## 1. Ringkasan Metrik Sebelum vs Sesudah Refactoring

| Indikator | Sebelum Refactoring (P4.01) | Sesudah Refactoring (P4.02) | Perubahan |
| :--- | :--- | :--- | :--- |
| Jumlah file Dart di `lib/` | 46 file | 69 file (+24 modular sub-widget/util, -1 wrapper legacy) | Struktur per fitur lebih granular |
| Ukuran `lesson_screen.dart` | 585 baris (`build()` 379 baris) | 278 baris (`build()` 77 baris) | **-52,5%** |
| Ukuran `quiz_screen.dart` | 455 baris (`build()` 272 baris) | 259 baris (`build()` 66 baris) | **-43,1%** |
| Ukuran `account_form_screen.dart` | 346 baris (`build()` 255 baris) | 162 baris (`build()` 46 baris) | **-53,2%** |
| Ukuran `refractometer_calibration_screen.dart` | 283 baris | 141 baris | **-50,2%** |
| Ukuran `explore_page.dart` | 275 baris | 90 baris | **-67,3%** |
| Ukuran `progress_page.dart` | 255 baris | 157 baris | **-38,4%** |
| Ukuran `module_completion_screen.dart` | 228 baris | 106 baris | **-53,5%** |
| Ukuran `home_page.dart` | 214 baris | 150 baris | **-29,9%** |
| Ukuran `quiz_result_screen.dart` | 211 baris | 108 baris | **-48,8%** |
| Ukuran `app_shell.dart` | 368 baris (`build()` 157 baris) | 318 baris (`build()` 62 baris) | **-13,6%** (`build()` **-60,5%**) |
| Warna hex `Color(0x...)` inline di luar `AppColors` & painter | > 20 kemunculan di 12 file UI | **0 kemunculan** | **-100%** |
| Status `flutter analyze` | Exit code `1` (4 info `prefer_initializing_formals`) | **0 issues (`No issues found!`, Exit code 0)** | **100% Bersih** |
| Status `flutter test` (25 test di 2 suite) | Gagal (SDK dirty + 1 timeout `pumpAndSettle`) | **25/25 Lulus (Exit code 0)** | **100% Hijau** |
| Perubahan pada direktori `test/` | - | **0 baris diubah** | Kontrak pengujian terjaga utuh |

---

## 2. Entri Log Refactoring per Area / Fitur

### Entri 01: Design Tokens, Utilitas Tanggal, dan Komponen Pilihan Jawaban Bersama
- **Acuan Temuan**: `[M-02]`, `[M-07]`, `[L-01]`, `[L-02]`
- **File Terdampak**:
  - `lib/core/constants/app_colors.dart` (diubah)
  - `lib/core/theme/app_theme.dart` (diubah)
  - `lib/core/utils/date_formatter.dart` (baru)
  - `lib/widgets/common/selectable_option_tile.dart` (baru)
  - `lib/widgets/common/feedback_card.dart` (diubah)
  - `lib/widgets/common/wide_button.dart` (diubah)
- **Masalah Sebelum Refactoring**:
  - Lebih dari 20 literal warna `Color(0x...)` tersebar langsung di 12 file widget UI sehingga menyulitkan pemeliharaan konsistensi tema.
  - Tiga layar berbeda (`LessonScreen`, `QuizScreen`, dan `SimulationScreen`) menduplikasi kode kartu pilihan jawaban `A/B/C/D` berbasis `InkWell` + `Container` + `String.fromCharCode(65 + index)` sepanjang masing-masing ~60 baris.
  - Pemformatan tanggal `DD/MM/YYYY` ditulis berulang di `AccountProfileScreen` dan `progress_cards.dart`, serta terdapat ekspresi ternary redundan `FontWeight.w600 : FontWeight.w600` di `AppTheme`.
- **Perubahan yang Dilakukan**:
  - Memusatkan seluruh token warna permukaan, status evaluasi, opsi kuis, *guest banner*, dan instrumen refraktometer ke `AppColors` dengan nilai hex identik 1:1.
  - Membuat komponen bersama `SelectableOptionTile` beserta enum `OptionVisualState` (`neutral`, `selected`, `correct`, `wrong`) di `lib/widgets/common/selectable_option_tile.dart` dengan parameter ukuran/warna fleksibel agar tampilan visual tiap layar tetap identik.
  - Mengekstrak utilitas `DateFormatter.formatDdMmYyyy` di `lib/core/utils/date_formatter.dart` dan menyederhanakan ternary redundan di `AppTheme`.
- **Dampak (Modularitas / Readability)**:
  - Menghilangkan 100% literal `Color(0x...)` liar di luar `AppColors` dan `MangroveScenePainter`.
  - Menghapus sekitar 160 baris kode UI duplikat untuk kartu pilihan jawaban di tiga fitur utama.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:05 +25: All tests passed!`, exit code `0`).

---

### Entri 02: Pembersihan Model Legacy, Kontrak Service Layer, dan `AppController`
- **Acuan Temuan**: `[H-06]`, `[M-03]`, `[M-04]`, `[M-05]`, `[M-07]`, `[M-08]`, serta 4 info `prefer_initializing_formals`
- **File Terdampak**:
  - `lib/models/local_profile.dart` (dihapus)
  - `lib/models/user_profile.dart` (diubah)
  - `lib/models/learning_module.dart` (diubah)
  - `lib/models/quiz_question.dart` (diubah)
  - `lib/main.dart` (diubah)
  - `lib/widgets/auth/auth_gate.dart` (diubah)
  - `lib/services/auth_service.dart` (diubah)
  - `lib/services/progress_service.dart` (diubah)
  - `lib/controllers/app_controller.dart` (diubah)
- **Masalah Sebelum Refactoring**:
  - Keberadaan wrapper usang `lib/models/local_profile.dart`, `typedef LocalProfile`, `LocalProfileCallback`, serialisasi mati (`storageId`, `toMap`, `fromMap`), getter mati (`QuizQuestion.question`, `answers`), dan alias `learningModules` menimbulkan kebingungan domain serta membuat penyebut modul di `ProgressCard` statis pada angka `5`.
  - `SupabaseAuthService` menduplikasi query tabel `profiles` beserta logika fallback metadata/email di `currentProfile()` dan `signIn()`.
  - `SupabaseProgressService` menduplikasi query tabel `certificates` di `loadProgress()` dan `getCertificate()` tanpa memakai `CertificateData.fromJson`.
  - Lima lokasi pemanggil `RequireLogin.guard` mengulang boilerplate 14 baris untuk pengecekan login dan aktivasi profil.
  - `AppController` memuat magic number `80`, pemanggilan *fire-and-forget* `_progressService.saveExploredTopic(id)` tanpa `unawaited`/penanganan error, serta memicu info analyzer `prefer_initializing_formals`.
- **Perubahan yang Dilakukan**:
  - Menghapus `lib/models/local_profile.dart`, alias `LocalProfile`, metode serialisasi mati di `UserProfile`, getter mati di `QuizQuestion`, serta alias `learningModules`; menggantinya secara konsisten dengan `UserProfile` dan `UserProfileCallback`.
  - Mengekstrak helper privat `_resolveProfileForUser()` pada `SupabaseAuthService` untuk menyatukan pembacaan profil dan konstruksi fallback.
  - Mengarahkan `SupabaseProgressService.loadProgress()` agar memanggil `getCertificate(profile)` secara langsung dan memanfaatkan `CertificateData.fromJson`.
  - Menambahkan helper `RequireLogin.ensureAuthenticated()` di `auth_gate.dart` (tetap mempertahankan signature publik `RequireLogin.guard()` agar pengujian `auth_gate_and_error_mapping_test.dart` tidak terpengaruh).
  - Memakai `this._authService` dan `this._progressService` pada constructor `AppController`, mengganti literal `80` dengan `AppConstants.quizPassingScore`, dan membungkus `saveExploredTopic` menggunakan `unawaited(...catchError(...))`.
- **Dampak (Modularitas / Readability)**:
  - Menghilangkan duplikasi query di layer data (`AuthService` berkurang dari 173 ke 154 baris; `ProgressService` berkurang dari 276 ke 256 baris) sehingga perubahan skema cukup dilakukan di satu titik.
  - Menyatukan terminologi domain ke `UserProfile` dan menjaga kompatibilitas penuh dengan seluruh fake services di `test/`.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:05 +25: All tests passed!`, exit code `0`).

---

### Entri 03: Modularisasi Halaman Autentikasi & Perbaikan Lifecycle `_authService`
- **Acuan Temuan**: `[H-03]`, `[M-05]`, serta 2 info `prefer_initializing_formals` pada `login_screen.dart`
- **File Terdampak**:
  - `lib/pages/auth/login_screen.dart` (diubah)
  - `lib/pages/auth/account_form_screen.dart` (diubah)
  - `lib/pages/auth/account_profile_screen.dart` (diubah)
  - `lib/pages/auth/widgets/account_form_header.dart` (baru)
  - `lib/pages/auth/widgets/account_form_fields.dart` (baru)
  - `lib/pages/auth/widgets/account_form_footer.dart` (baru)
  - `lib/pages/auth/widgets/profile_identity_card.dart` (baru)
- **Masalah Sebelum Refactoring**:
  - `AccountFormScreen` merupakan God Widget sepanjang 346 baris (`build()` 255 baris) yang mencampur header brand, ilustrasi `MangroveScene`, validasi 4 field form, tombol aksi, dan catatan footer dalam satu metode `build()`.
  - Field `late final AuthService _authService;` diinisialisasi di dalam `didChangeDependencies()`, yang berisiko memicu crash `LateInitializationError` apabila Flutter memanggil ulang `didChangeDependencies()` saat pohon `InheritedWidget` berubah.
  - Constructor `LoginScreen` dan `RegisterScreen` memicu temuan lint `prefer_initializing_formals`.
- **Perubahan yang Dilakukan**:
  - Mengubah deklarasi `late final AuthService _authService;` menjadi `late AuthService _authService;` pada `_AccountFormScreenState` sehingga aman terhadap pemanggilan ulang `didChangeDependencies()`.
  - Memecah UI `AccountFormScreen` menjadi tiga sub-widget terfokus: `AccountFormHeader`, `AccountFormFields`, dan `AccountFormFooter` di `lib/pages/auth/widgets/` tanpa mengubah teks maupun aturan validasi yang berjalan.
  - Mengekstrak kartu identitas profil dari `AccountProfileScreen` ke `ProfileIdentityCard` dan memakai `DateFormatter.formatDdMmYyyy`.
  - Memperbarui constructor `LoginScreen` dan `RegisterScreen` agar menggunakan `this._authService` dan `UserProfileCallback`.
- **Dampak (Modularitas / Readability)**:
  - `account_form_screen.dart` menyusut dari **346 baris menjadi 162 baris** (`build()` menyusut dari 255 menjadi 46 baris), dan `account_profile_screen.dart` menyusut dari **149 menjadi 106 baris**.
  - Menghilangkan potensi crash `LateInitializationError` pada siklus hidup layar autentikasi.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:07 +25: All tests passed!`, exit code `0`).

---

### Entri 04: Modularisasi `LessonScreen`, `LearnPage`, dan `ModuleCompletionScreen`
- **Acuan Temuan**: `[H-01]`, `[M-02]`, `[M-04]`, `[M-06]`, `[M-07]`, `[L-01]`, `[L-02]`
- **File Terdampak**:
  - `lib/pages/learn/lesson_screen.dart` (diubah)
  - `lib/pages/learn/learn_page.dart` (diubah)
  - `lib/pages/learn/module_completion_screen.dart` (diubah)
  - `lib/pages/learn/widgets/learn_cards.dart` (diubah)
  - `lib/pages/learn/widgets/lesson_header_section.dart` (baru)
  - `lib/pages/learn/widgets/lesson_materials_section.dart` (baru)
  - `lib/pages/learn/widgets/lesson_module_quiz_section.dart` (baru)
  - `lib/pages/learn/widgets/learn_course_progress_banner.dart` (baru)
  - `lib/pages/learn/widgets/module_completion_cards.dart` (baru)
- **Masalah Sebelum Refactoring**:
  - `LessonScreen` (585 baris; `build()` 379 baris) menggabungkan pemuatan materi/soal, tiga blok `RequireLogin.guard` berulang, kotak *takeaway* `"Ingat poin ini"` yang diduplikasi dua kali, kartu peluncur kuis multi-soal, serta mesin kuis inline 1 soal dalam satu file monolitik.
  - Blok `catch (_)` kosong di `_loadContent()` menelan error tanpa jejak diagnostik.
  - Pengiriman jawaban kuis merakit `Map<String, dynamic>` secara manual tanpa memakai model `QuizAnswerSubmission`, dan batas skor kelulusan masih memakai angka literal `80`.
- **Perubahan yang Dilakukan**:
  - Memecah tampilan `LessonScreen` menjadi `LessonHeaderSection`, `LessonMaterialsSection` (beserta komponen reusable `TakeawayCalloutCard`), dan `LessonModuleQuizSection` (memanfaatkan `SelectableOptionTile` bersama).
  - Mengganti tiga blok `RequireLogin.guard` berulang di `LessonScreen` dengan `RequireLogin.ensureAuthenticated`, menggunakan `QuizAnswerSubmission.toJson()` saat mengirim jawaban kuis, mengganti literal `80` dengan `AppConstants.quizPassingScore`, menggunakan `.padLeft(2, '0')` untuk penomoran dua digit, serta menambahkan `debugPrint` pada blok fallback `_loadContent()`.
  - Mengekstrak `LearnCourseProgressBanner` dari `LearnPage` serta `ModuleCompletionStatsCard` dan `NextModulePreviewCard` dari `ModuleCompletionScreen` ke `lib/pages/learn/widgets/`.
- **Dampak (Modularitas / Readability)**:
  - `lesson_screen.dart` turun drastis dari **585 baris menjadi 278 baris** (`build()` turun dari 379 menjadi 77 baris), `learn_page.dart` turun dari **198 menjadi 149 baris**, dan `module_completion_screen.dart` turun dari **228 menjadi 106 baris**.
  - Menghilangkan duplikasi kotak *takeaway* dan kartu pilihan jawaban kuis modul tanpa mengubah tampilan maupun alur penyelesaian modul.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:07 +25: All tests passed!`, exit code `0`).

---

### Entri 05: Modularisasi `QuizScreen` dan `QuizResultScreen`
- **Acuan Temuan**: `[H-04]`, `[M-02]`, `[M-06]`, `[M-07]`, `[L-02]`
- **File Terdampak**:
  - `lib/pages/quiz/quiz_screen.dart` (diubah)
  - `lib/pages/quiz/quiz_result_screen.dart` (diubah)
  - `lib/pages/quiz/widgets/quiz_status_views.dart` (baru)
  - `lib/pages/quiz/widgets/quiz_question_content.dart` (baru)
  - `lib/pages/quiz/widgets/quiz_result_sections.dart` (baru)
- **Masalah Sebelum Refactoring**:
  - `QuizScreen` (455 baris; `build()` 272 baris) merender 5 variasi state layar penuh (hasil evaluasi, loading bank soal, error jaringan, bank soal kosong, serta pengerjaan soal dan loading submit) di dalam satu metode `build()`.
  - Kartu opsi jawaban dan warna hex evaluasi ditulis secara inline, serta payload pengiriman jawaban belum memanfaatkan `QuizAnswerSubmission.toJson()`.
- **Perubahan yang Dilakukan**:
  - Mengekstrak state layar status ke `QuizLoadingView`, `QuizErrorView`, `QuizEmptyView`, dan `QuizSubmittingBody` pada `lib/pages/quiz/widgets/quiz_status_views.dart`.
  - Mengekstrak tampilan pengerjaan soal ke `QuizQuestionContent` dan `QuizPromptCard` pada `lib/pages/quiz/widgets/quiz_question_content.dart` dengan memanfaatkan `SelectableOptionTile`.
  - Mengekstrak ringkasan nilai dan daftar pembahasan server dari `QuizResultScreen` ke `QuizScoreSummaryCard` serta `QuizEvaluationList` di `lib/pages/quiz/widgets/quiz_result_sections.dart`.
  - Menggunakan `QuizAnswerSubmission.toJson()` pada `_submitAllAnswers()` dan `.padLeft(2, '0')` untuk format nomor soal/modul.
- **Dampak (Modularitas / Readability)**:
  - `quiz_screen.dart` berkurang dari **455 baris menjadi 259 baris** (`build()` menyusut dari 272 menjadi 66 baris), dan `quiz_result_screen.dart` berkurang dari **211 menjadi 108 baris**.
  - Setiap state layar kuis kini terisolasi dalam widget tersendiri yang mudah dibaca dan dipelihara.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:07 +25: All tests passed!`, exit code `0`).

---

### Entri 06: Modularisasi Layar Simulasi Lapangan & Ekstraksi Konstanta Skenario
- **Acuan Temuan**: `[M-01]`, `[M-02]`, `[M-06]`, `[M-07]`
- **File Terdampak**:
  - `lib/pages/simulation/refractometer_calibration_screen.dart` (diubah)
  - `lib/pages/simulation/simulation_screen.dart` (diubah)
  - `lib/pages/simulation/planting_sequence_screen.dart` (diubah)
  - `lib/pages/simulation/sequence_diagnostic_screen.dart` (diubah)
  - `lib/pages/simulation/widgets/refractometer_dial.dart` (baru)
  - `lib/pages/simulation/widgets/calibration_slider_card.dart` (baru)
  - `lib/pages/simulation/widgets/salinity_reading_option_tile.dart` (baru)
  - `lib/pages/simulation/widgets/simulation_scenario_card.dart` (baru)
  - `lib/pages/simulation/widgets/planting_sequence_widgets.dart` (baru)
  - `lib/pages/simulation/widgets/diagnostic_step_tile.dart` (baru)
- **Masalah Sebelum Refactoring**:
  - `RefractometerCalibrationScreen` (283 baris) menyatukan visualisasi lensa instrumen, kartu slider koreksi, dan daftar opsi pembacaan dalam satu `build()` panjang dengan angka skenario hardcoded (`35`, `32`, `-5`, `5`, `0.72`) serta literal warna hex.
  - `SimulationScreen` membangun ulang kartu pilihan jawaban `A/B/C/D` sendiri.
  - `PlantingSequenceScreen` melewati `LearningRepository.getPlantingSteps()` dan langsung mengakses konstanta global `correctPlantingSteps`.
- **Perubahan yang Dilakukan**:
  - Mendefinisikan konstanta skenario eksplisit (`_baseSalinityPsu`, `_targetSalinityPsu`, `_minOffsetPsu`, `_maxOffsetPsu`, `_offsetDivisions`, `_activityProgress`) di `RefractometerCalibrationScreen`, serta memecah komponennya menjadi `RefractometerDial`, `CalibrationSliderCard`, dan `SalinityReadingOptionTile`.
  - Mengganti daftar opsi di `SimulationScreen` dengan `SelectableOptionTile` dan mengekstrak kartu skenario ke `SimulationScenarioCard`.
  - Menghubungkan `PlantingSequenceScreen` ke `LearningRepository.getPlantingSteps()` (dengan fallback aman ke `correctPlantingSteps`), serta mengekstrak `TidalWindowBanner`, `PlantingStepReorderTile`, dan `DiagnosticStepTile` ke `lib/pages/simulation/widgets/`.
- **Dampak (Modularitas / Readability)**:
  - `refractometer_calibration_screen.dart` berkurang dari **283 menjadi 141 baris**, `planting_sequence_screen.dart` dari **217 menjadi 149 baris**, `sequence_diagnostic_screen.dart` dari **207 menjadi 127 baris**, dan `simulation_screen.dart` dari **175 menjadi 117 baris**.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:06 +25: All tests passed!`, termasuk widget test simulasi kalibrasi refraktometer di `characterization_test.dart`, exit code `0`).

---

### Entri 07: Perapian `ProgressPage`, `HomePage`, `ExplorePage`, dan `AppShell`
- **Acuan Temuan**: `[H-02]`, `[H-05]`, `[M-04]`, `[M-05]`, `[M-06]`, `[M-07]`, `[M-08]`
- **File Terdampak**:
  - `lib/pages/progress/progress_page.dart` (diubah)
  - `lib/pages/progress/widgets/progress_cards.dart` (diubah)
  - `lib/pages/progress/widgets/progress_overview_card.dart` (baru)
  - `lib/pages/progress/widgets/achievements_grid.dart` (baru)
  - `lib/pages/home/home_page.dart` (diubah)
  - `lib/pages/home/widgets/home_cards.dart` (diubah)
  - `lib/pages/home/widgets/home_header_bar.dart` (baru)
  - `lib/pages/explore/explore_page.dart` (diubah)
  - `lib/pages/explore/widgets/topic_detail_sheet.dart` (baru)
  - `lib/pages/explore/widgets/explore_topic_widgets.dart` (baru)
  - `lib/widgets/mangrove_scene/mangrove_scene.dart` (diubah)
  - `lib/pages/app_shell.dart` (diubah)
  - `lib/pages/widgets/app_shell_views.dart` (baru)
- **Masalah Sebelum Refactoring**:
  - Cabang pengguna tamu di `ProgressPage` membungkus konten di dalam `Scaffold` dan `SafeArea` bersarang di bawah `Scaffold` milik `AppShell`.
  - `IndexedStack` di `AppShell` membiarkan seluruh `AnimationController..repeat()` milik `MangroveScene` dan `HotspotButton` pada tab nonaktif (`HomePage` dan `ExplorePage`) terus berdetak 60fps di latar belakang, memboroskan siklus render dan menyebabkan `pumpAndSettle()` timeout pada tab lain.
  - `HomePage` (`ProgressCard`) menampilkan jumlah modul statis dari `learningModules.length`, sementara `ExplorePage`, `MangroveScene`, dan `ProgressPage` melewati `LearningRepository.getExplorerTopics()`.
  - `AppShell` menampung UI loading, layar error inisialisasi, `NavigationBar`, boilerplate `RequireLogin.guard`, serta pemanggilan `recordSimulation` tanpa `unawaited`/penanganan error dalam satu file besar.
- **Perubahan yang Dilakukan**:
  - Menghapus `Scaffold` + `SafeArea` bersarang pada cabang tamu di `ProgressPage`, mengganti angka literal `80` dengan `AppConstants.quizPassingScore`, serta mengekstrak `ProgressOverviewCard` dan `AchievementsGrid` ke `lib/pages/progress/widgets/`.
  - Mengekstrak `HomeHeaderBar` ke `lib/pages/home/widgets/home_header_bar.dart` dan meneruskan `totalModules: effectiveTotal` secara dinamis ke `ProgressCard`.
  - Mengekstrak `TopicDetailSheet`, `InteractiveSceneCard`, dan `TopicTile` ke `lib/pages/explore/widgets/` (tetap melakukan `export ... show TopicTile` di `explore_page.dart`), serta menghubungkan `ExplorePage`, `MangroveScene`, dan `ProgressPage` ke `LearningRepository.getExplorerTopics()`.
  - Membungkus setiap halaman tab di `IndexedStack` pada `AppShell` dengan `TickerMode(enabled: controller.tab == index)` agar animasi latar otomatis berhenti saat tab tidak aktif, mengekstrak `AppShellLoadingView`, `AppShellInitErrorView`, dan `AppShellBottomNavBar` ke `lib/pages/widgets/app_shell_views.dart`, memakai `RequireLogin.ensureAuthenticated`, serta membungkus pencatatan simulasi lewat helper `_recordSimulationSafely` berbasis `unawaited`.
- **Dampak (Modularitas / Readability)**:
  - `explore_page.dart` menyusut dari **275 menjadi 90 baris**, `progress_page.dart` dari **255 menjadi 157 baris**, `home_page.dart` dari **214 menjadi 150 baris**, dan metode `AppShell.build()` dari **157 menjadi 62 baris**.
  - Menghentikan 7 ticker animasi berulang pada tab nonaktif sekaligus memulihkan kelulusan widget test interaksi lintas-tab di `characterization_test.dart` tanpa menyentuh file test.
- **Status Verifikasi `flutter test`**:
  - **LULUS** (`00:06 +25: All tests passed!`, exit code `0`).

---

## 3. Daftar Temuan Fungsional yang Ditunda (Deferred ke Task P4.08)

Sesuai arahan eksekusi P4.02 (Opsi A: murni refactoring struktural tanpa mengubah salinan teks maupun perilaku alur bisnis), temuan bug fungsional dan ketidaksesuaian konten berikut dicatat secara eksplisit untuk diserahkan kepada **PIC Automated Testing & Defect Resolution (Adhan)** pada tahap **Task P4.08**:

| ID Temuan | Lokasi Terkait | Deskripsi Cacat Fungsional / Konten yang Ditunda | Rekomendasi Tindakan pada P4.08 |
| :--- | :--- | :--- | :--- |
| **`[H-01]`** | `lib/pages/learn/lesson_screen.dart` & `lib/pages/learn/widgets/lesson_module_quiz_section.dart` | 1) Tombol utama di bagian bawah layar belum dikunci berdasarkan status `_hasPassedModuleQuiz` ketika modul memiliki kuis.<br>2) Saat `widget.alreadyCompleted == true`, label tombol berubah menjadi `'Kembali ke Jalur Belajar'`, namun `onPressed` masih memanggil `_handleComplete` (menembak ulang RPC `completeModule` dan membuka `ModuleCompletionScreen`) alih-alih kembali (`Navigator.pop()`).<br>3) Kuis modul 1 soal masih dirender inline, terpisah dari alur `QuizScreen` yang dipakai untuk kuis > 1 soal. | Pisahkan handler tombol ketika `alreadyCompleted == true` ke `Navigator.of(context).pop()`, kunci penyelesaian modul baru hingga kuis modul lulus (atau konsisten dengan validasi RPC `P0004`), dan tambahkan widget test regresi penyelesaian modul. |
| **`[H-02]`** | `lib/pages/progress/progress_page.dart` & `lib/pages/app_shell.dart` | Saat pengguna tamu berhasil autentikasi melalui `AuthGatePromptCard` di tab Progres, callback `onLoginSuccess: (_) async { if (onLogin != null) onLogin!(); }` mengabaikan objek `UserProfile` yang dikembalikan dan justru memanggil `_openAccount` (membuka `LoginScreen` baru sementara `controller.profile` tetap `null`). *(Catatan: `Scaffold` bersarang pada `[H-02]` sudah dibersihkan di P4.02).* | Ubah kontrak callback login pada `ProgressPage` agar meneruskan `UserProfile` langsung ke `controller.activateProfile(profile)` dan tambahkan pengujian alur login tamu dari tab Progres. |
| **`[H-03]`** | `lib/pages/auth/account_form_screen.dart`, `lib/pages/auth/widgets/account_form_fields.dart`, `lib/pages/auth/widgets/account_form_footer.dart`, `lib/pages/auth/account_profile_screen.dart`, `lib/pages/auth/welcome_screen.dart`, `lib/core/utils/app_error_mapper.dart` | 1) Tiga layar autentikasi (`AccountFormScreen`, `AccountProfileScreen`, `WelcomeScreen`) masih memuat narasi era prototipe lokal (*"Akun tersimpan hanya di perangkat ini... tidak tersinkron ke server"*).<br>2) Validator kata sandi di `AccountFormFields` mewajibkan minimal **8 karakter**, sedangkan `AppErrorMapper._mapAuthException` menampilkan pesan minimal **6 karakter**.<br>3) Perpindahan Login <-> Register di `AccountFormScreen._switchAuthMode()` masih menggunakan `Navigator.push` biasa sehingga berpotensi menumpuk route. *(Catatan: risiko `LateInitializationError` dan pemecahan God Widget pada `[H-03]` sudah diselesaikan di P4.02).* | Selaraskan teks informasi akun dengan arsitektur cloud Supabase, seragamkan aturan panjang minimum kata sandi (beserta penyesuaian assertion di test jika diperlukan), dan ganti `Navigator.push` antar-form auth menjadi `pushReplacement`. |
| **Catatan Tambahan (`[H-04]`, `[H-05]`)** | `lib/pages/quiz/quiz_screen.dart`, `lib/pages/app_shell.dart` | 1) Fallback `_selectedAnswers[q.id] ?? 0` pada `QuizScreen._submitAllAnswers()` tetap dipertahankan agar tidak mengubah perilaku submit saat ini, namun sebaiknya divalidasi eksplisit.<br>2) Kondisi error inisialisasi di `AppShell` (`!controller.hasCompletedWelcome && controller.profile == null`) menyembunyikan pesan error `init()` bagi pengguna lama yang pernah menyelesaikan layar sambutan. | Tambahkan guard validasi kelengkapan jawaban sebelum RPC `submitQuiz` dipanggil dan tambahkan umpan balik non-intrusif (mis. `SnackBar`/banner retry) jika `init()` gagal setelah `WelcomeScreen` pernah dilewati. |
