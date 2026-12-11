# Laporan Audit Kualitas Kode & Struktur Aplikasi RooveyLearn (Task P4.01)

- **Proyek**: RooveyLearn (`rooveylearn` v0.1.0+1)
- **Fase / Task**: Phase 4 / P4.01 Code Audit Struktur Aplikasi
- **PIC**: Saimon (Code Quality & Refactoring)
- **Cakupan Audit**: Seluruh 46 file di `lib/` (7.911 baris), 3 file di `test/` (885 baris), `pubspec.yaml`, dan `analysis_options.yaml`
- **Lingkungan Pengujian**: Flutter 3.47.8 (channel stable), Dart 3.13.7, Windows

---

## 1. Ringkasan Eksekutif

Struktur dasar RooveyLearn sebenarnya sudah cukup rapi: folder `models/`, `repositories/`, `services/`, `controllers/`, `pages/`, dan `widgets/` sudah terpisah, dan *dependency injection* lewat `Provider` di `lib/main.dart` sudah berjalan baik sehingga unit test bisa memakai *fake services*. Aturan dasar seperti `prefer_const_constructors` dan `avoid_print` juga dipatuhi penuh; tidak ada satu pun pemanggilan `print()` liar di seluruh proyek.

Masalah utama yang muncul saat ini kebanyakan berasal dari transisi aplikasi yang tadinya berupa prototipe lokal menjadi aplikasi terintegrasi Supabase:

1. Empat layar utama (`lesson_screen.dart`, `quiz_screen.dart`, `app_shell.dart`, dan `account_form_screen.dart`) tumbuh menjadi file besar antara 346 sampai 585 baris. Pengambilan data, logika form atau kuis, navigasi, dan ratusan baris widget bercampur di dalam satu `build()` tanpa dipecah ke komponen kecil.
2. Beberapa bug dan teks sisa prototipe lokal masih terbawa. Login dari tab Progres (`progress_page.dart`) tidak memanggil `AppController.activateProfile()`, tombol selesai di `lesson_screen.dart` belum memperhitungkan status kelulusan kuis modul maupun status `alreadyCompleted`, dan tiga layar autentikasi masih menampilkan teks bahwa akun hanya tersimpan lokal dan tidak tersinkron ke server.
3. Cara UI mengakses state masih terbelah dua. `AppShell` mengirim puluhan parameter dan callback ke tab utama, tetapi layar turunan seperti `LessonScreen` dan `QuizScreen` mengambil `AppController` dan `LearningRepository` langsung via `context.read()`.
4. Sisa wrapper lama (`lib/models/local_profile.dart`, `typedef LocalProfile`, alias `learningModules`), warna hex inline di luar `AppColors`, serta duplikasi kartu opsi jawaban di 3 layar membuat perubahan kecil di UI harus diulang di banyak tempat.

---

## 2. Baseline `flutter analyze` dan `flutter test`

Pengukuran baseline dilakukan tanpa mengubah satu baris kode pun di `lib/` maupun `test/`.

### 2.1 Hasil `flutter analyze`

- **Status**: Exit code `1` (0 error, 0 warning, 4 info)
- **Durasi**: 5,2 detik

| Severity | Rule | Lokasi | Detail Temuan |
| :--- | :--- | :--- | :--- |
| `info` | `prefer_initializing_formals` | `lib/controllers/app_controller.dart:15:9` | Parameter `authService` diinisialisasi via initializer list (`_authService = authService`), disarankan memakai `this._authService` pada Dart 3.13. |
| `info` | `prefer_initializing_formals` | `lib/controllers/app_controller.dart:16:9` | Parameter `progressService` diinisialisasi via initializer list (`_progressService = progressService`), disarankan memakai `this._progressService`. |
| `info` | `prefer_initializing_formals` | `lib/pages/auth/login_screen.dart:13:8` | Constructor `LoginScreen` menginisialisasi `_authService = authService` via initializer list. |
| `info` | `prefer_initializing_formals` | `lib/pages/auth/login_screen.dart:31:8` | Constructor `RegisterScreen` menginisialisasi `_authService = authService` via initializer list. |

Catatan: Keempat pesan `info` ini muncul karena `pubspec.yaml` menetapkan SDK `>=3.13.0 <4.0.0`, sehingga fitur *private named parameters* (Dart 3.12+) aktif dan linter menyarankan bentuk `this._field` untuk parameter bernama yang mengisi field privat.

### 2.2 Hasil `flutter test`

- **Perintah**: `flutter test --reporter expanded`
- **Status**: Exit code `1` (0 lulus, 2 suite gagal saat kompilasi kernel SDK)
- **Suite Terdampak**:
  - `test/auth_gate_and_error_mapping_test.dart` (gagal pada fase `loading`)
  - `test/characterization_test.dart` (gagal pada fase `loading`)

**Diagnosis Akar Masalah Baseline Test:**
Kegagalan ini bukan disebabkan oleh kesalahan sintaks atau tipe di kode proyek `lib/` maupun `test/`, melainkan oleh kondisi *dirty working tree* pada instalasi Flutter SDK lokal di mesin host (`C:\Flutter\flutter`). Sejumlah file internal SDK seperti `packages/flutter/lib/src/painting/text_painter.dart:612` dan `packages/flutter_test/lib/src/accessibility.dart:568` tercatat mengalami modifikasi lokal menjadi sintaks `this._field` (*private named parameters*, membutuhkan bahasa Dart >= 3.12), padahal `packages/flutter/pubspec.yaml` milik SDK masih mengunci `sdk: ^3.11.0-0` (`languageVersion: "3.11"` pada `.dart_tool/package_config.json`).

Sebelum memulai task perubahan kode pada P4.02 dan seterusnya, direktori Flutter SDK host wajib dipulihkan terlebih dahulu (misalnya menjalankan `git -C C:\Flutter\flutter checkout -- .` diikuti `flutter doctor`) agar kedua suite pengujian kembali berfungsi sebagai jaring pengaman regresi.

---

## 3. Daftar Temuan Audit Kode

Temuan dikelompokkan berdasarkan tingkat prioritas (**High**, **Medium**, **Low**) dengan acuan dampak terhadap kebenaran perilaku aplikasi, kemudahan pemeliharaan, dan risiko regresi saat pengembangan lanjutan.

### 3.1 Prioritas High

#### [H-01] God Widget pada `LessonScreen` dengan Duplikasi Mesin Kuis dan Celah Penyelesaian Modul
- **Lokasi**: `lib/pages/learn/lesson_screen.dart:15-585` (585 baris; metode `build()` mencakup 379 baris di `207-585`)
- **Kategori**: God Widget, Duplikasi Logika, & Konsistensi State
- **Detail Masalah**:
  - `_LessonScreenState` menangani pengambilan materi dan soal langsung dari `LearningRepository` (`48-74`), manajemen sesi kuis inline, pengecekan login berulang, pemanggilan RPC penyelesaian modul, serta seluruh rendering UI dalam satu kelas tunggal.
  - Terdapat dua jalur kuis modul yang berbeda di dalam satu layar: jika `_moduleQuestions.length > 1` (`374-438`), layar menampilkan kartu pembuka `QuizScreen`; namun jika soal berjumlah 1 (`439-558`), layar merender mesin kuis sendiri lengkap dengan state `_selectedAnswer`, pewarnaan opsi, `FeedbackCard`, dan submit RPC di `_submitModuleQuiz()` (`153-204`).
  - Blok `catch (_)` kosong pada `_loadContent()` (`57-59` dan `67-69`) menelan semua kegagalan jaringan tanpa membedakan kondisi materi kosong vs gagal koneksi.
  - Field `_hasPassedModuleQuiz` (`40`, diperbarui di `100` dan `193`) hanya dipakai untuk mengubah tampilan kartu kuis, tetapi tidak pernah dipakai untuk mengunci tombol utama `"Selesaikan Modul"` di baris `563-580` (`onPressed: _isSubmitting ? null : _handleComplete`). Selain itu, ketika `widget.alreadyCompleted` bernilai `true`, label tombol berubah menjadi `'Kembali ke Jalur Belajar'` (`575-577`), tetapi `onPressed` tetap memanggil `_handleComplete` (`564`) yang menembak ulang RPC `completeModule` dan membuka `ModuleCompletionScreen`, bukan kembali ke halaman sebelumnya.

#### [H-02] Bug Alur Login Tamu pada `ProgressPage` dan `Scaffold` Bersarang
- **Lokasi**: `lib/pages/progress/progress_page.dart:43-66` dan `lib/pages/app_shell.dart:322`
- **Kategori**: Coupling Callback & Cacat Fungsional
- **Detail Masalah**:
  - Saat pengguna tamu membuka tab Progres (`profile == null`), `ProgressPage` merender `AuthGatePromptCard` (`56-61`). Di dalam `AuthGatePromptCard` (`lib/widgets/auth/auth_gate.dart:91-99`), tombol `"Masuk ke Akun"` dan `"Daftar Akun Baru"` sudah membuka `LoginScreen` / `RegisterScreen` dan meneruskan `UserProfile` hasil autentikasi ke callback `onLoginSuccess`.
  - Namun pada `progress_page.dart:58-60`, callback tersebut ditulis `onLoginSuccess: (_) async { if (onLogin != null) onLogin!(); }` yang membuang objek `UserProfile` dan justru memanggil `_openAccount(controller)` (`app_shell.dart:32-42`). Karena `controller.activateProfile(profile)` tidak pernah dipanggil, `controller.profile` tetap `null` (tetap dianggap tamu di UI meskipun sesi Supabase Auth sudah terbentuk) dan `_openAccount` sempat mendorong `LoginScreen` kedua sebelum `popUntil` berjalan.
  - Selain itu, cabang tamu di `progress_page.dart:44` membungkus konten dengan `Scaffold` baru di dalam `Scaffold` utama milik `AppShell` (`app_shell.dart:327`).

#### [H-03] God Widget pada `AccountFormScreen`, Residu Narasi Akun Lokal, dan Risiko `LateInitializationError`
- **Lokasi**: `lib/pages/auth/account_form_screen.dart:12-346` (346 baris; metode `build()` 255 baris di `91-345`), `lib/pages/auth/account_profile_screen.dart:133-136`, `lib/pages/auth/welcome_screen.dart:84-88`, dan `lib/core/utils/app_error_mapper.dart:98-101`
- **Kategori**: God Widget, Lifecycle Bug, & Inkonsistensi Konten/Validasi
- **Detail Masalah**:
  - Satu widget menangani form Login sekaligus Register melalui 15 titik percabangan `isRegister` di dalam satu metode `build()`.
  - Field `late final AuthService _authService;` (`account_form_screen.dart:34`) diinisialisasi di dalam `didChangeDependencies()` (`40-43`). Karena Flutter dapat memanggil `didChangeDependencies()` lebih dari sekali selama siklus hidup state, pengisian ulang ke variabel `late final` berisiko memicu crash `LateInitializationError` saat terjadi perubahan `InheritedWidget` di atasnya.
  - Tiga layar autentikasi masih memuat teks dari era prototipe non-server yang bertentangan langsung dengan arsitektur Supabase:
    - `account_form_screen.dart:251-253`: *"Kata sandi lokal tidak dapat dipulihkan. Kata sandi tidak disimpan oleh aplikasi."*
    - `account_form_screen.dart:324`: *"Akun tersimpan hanya di perangkat ini. Kata sandi tidak disimpan, dan akun tidak tersinkron ke server."*
    - `account_profile_screen.dart:134-135` dan `welcome_screen.dart:85` memuat klaim serupa.
  - Validasi panjang kata sandi tidak konsisten: validator form di `account_form_screen.dart:219-220` menolak sandi di bawah **8 karakter**, sedangkan `AppErrorMapper._mapAuthException` (`app_error_mapper.dart:100`) menerjemahkan error Supabase menjadi *"Kata sandi minimal terdiri dari 6 karakter."*
  - Navigasi silang Login ke Register di `account_form_screen.dart:287-299` menggunakan `Navigator.push` biasa (bukan `pushReplacement`), sehingga perpindahan berulang antar-mode menumpuk route tanpa batas.

#### [H-04] God Widget pada `QuizScreen` dengan Penggabungan 5 State Layar dalam Satu File
- **Lokasi**: `lib/pages/quiz/quiz_screen.dart:11-455` (455 baris; metode `build()` 272 baris di `183-454`)
- **Kategori**: God Widget & Pemisahan Tanggung Jawab
- **Detail Masalah**:
  - `_QuizScreenState` mencampur orkestrasi data (`LearningRepository.getQuizQuestions` di `54-58` dan `AppController.submitQuiz` di `95-100`) dengan 5 variasi layar penuh di dalam satu metode `build()`: tampilan hasil `QuizResultScreen` (`184-194`), loading bank soal (`196-212`), error jaringan (`214-243`), bank soal kosong (`245-281`), serta tampilan pengerjaan kuis beserta indikator pengiriman (`288-453`).
  - Pada `_submitAllAnswers()` (`87-92`), ekspresi `'selected_option': _selectedAnswers[q.id] ?? 0` secara diam-diam mengirim indeks opsi `0` apabila terdapat pertanyaan yang belum sempat dipilih, alih-alih memvalidasi bahwa seluruh soal telah memiliki jawaban.

#### [H-05] `AppShell` Menjadi Bottleneck Navigasi, Rebuild Global, dan Penelan Error Inisialisasi
- **Lokasi**: `lib/pages/app_shell.dart:24-368` (368 baris)
- **Kategori**: Arsitektur UI, Coupling, & Manajemen State
- **Detail Masalah**:
  - `_AppShellState` menampung 9 metode pembuka halaman (`32-208`) yang merakit route beserta logika bisnis di dalam closure (seperti pencatatan tipe simulasi, hardcode `moduleId: 3` pada `169`, `185`, `201`, dan pesan syarat 5 modul di `146`).
  - Pemanggilan `context.watch<AppController>()` pada akar `AppShell.build()` (`212`) memicu pembangunan ulang seluruh `IndexedStack` beserta keempat halaman tab (`HomePage`, `ExplorePage`, `LearnPage`, `ProgressPage` di `280-325`) setiap kali state mana pun di `AppController` berubah.
  - Kondisi layar error di baris `229` (`if (controller.errorMessage != null && !controller.hasCompletedWelcome && controller.profile == null)`) membuat kegagalan `init()` diabaikan sepenuhnya tanpa umpan balik visual apabila pengguna sudah pernah melewati `WelcomeScreen` sebelumnya.

#### [H-06] Pencampuran Pola Akses State dan Coupling Lintas Lapisan pada `AppController` & `ProgressService`
- **Lokasi**: `lib/controllers/app_controller.dart:10-273`, `lib/services/progress_service.dart:62-276`, `lib/main.dart:14-27`
- **Kategori**: Coupling Arsitektur & Kebocoran Storage
- **Detail Masalah**:
  - Halaman tab utama dirancang menerima data lewat puluhan parameter constructor dari `AppShell` (`HomePage` 11 parameter, `LearnPage` 13 parameter, `ProgressPage` 10 parameter), tetapi halaman turunan seperti `LessonScreen` (`49, 77, 110, 155`) dan `QuizScreen` (`54, 95`) mengambil `AppController` dan `LearningRepository` langsung lewat `context.read` sambil tetap menerima callback dari `AppShell`.
  - Constructor `AppController` (`app_controller.dart:17`) menginstansiasi langsung kelas konkret `SupabaseLearningRepository()` sebagai fallback default.
  - `ProgressService` dan `SupabaseProgressService` (`progress_service.dart:80-84, 248-275`) menyatukan dua domain penyimpanan yang berbeda: progres akademik berbasis akun di server Supabase dan preferensi perangkat lokal di `SharedPreferences` (`welcome_completed_v1`, `explored_topics_v1`). Dampaknya terlihat pada `AppController.signOut()` (`app_controller.dart:179-188`): `_exploredTopics.clear()` hanya mengosongkan memori, sedangkan daftar topik di `SharedPreferences` tidak dihapus sehingga muncul kembali pada sesi berikutnya.
  - `SupabaseProgressService.recordSimulationAttempt` (`progress_service.dart:228`) membaca `_client.auth.currentUser` secara langsung, berbeda dengan metode lain di kelas yang sama yang menerima parameter `UserProfile`.
  - `lib/main.dart:14-27` bertindak sebagai *god barrel file* yang mengekspor ulang 14 modul internal hanya agar file pengujian dapat mengimpor satu pintu `package:rooveylearn/main.dart`.

---

### 3.2 Prioritas Medium

#### [M-01] `RefractometerCalibrationScreen` Terlalu Padat dengan Angka Skenario Hardcoded
- **Lokasi**: `lib/pages/simulation/refractometer_calibration_screen.dart:7-283` (283 baris)
- **Kategori**: Ukuran Widget & Maintainability
- **Detail Masalah**:
  - Visualisasi lensa refraktometer (`74-149`), panel slider kalibrasi (`151-209`), dan daftar opsi pembacaan (`216-264`) ditulis menyatu di dalam satu metode `build()` sepanjang 259 baris.
  - Konstanta domain skenario tersebar sebagai *magic numbers*: nilai dasar `35` (`24`), nilai target `32` (`25, 185, 218`), batas slider `-5` sampai `5` (`190-192`), serta `progress: 0.72` (`29`).
  - Gradien lensa di baris `91-94` memakai literal hex `Color(0xFF145B56)`, `Color(0xFF203A38)`, dan `Color(0xFFFFFFFF)` alih-alih mereferensikan `AppColors.forest`, `AppColors.forestDeep`, dan `AppColors.paper`.

#### [M-02] Duplikasi Komponen Kartu Pilihan Jawaban di Tiga Layar Berbeda
- **Lokasi**: `lib/pages/learn/lesson_screen.dart:445-526`, `lib/pages/quiz/quiz_screen.dart:383-434`, dan `lib/pages/simulation/simulation_screen.dart:79-142`
- **Kategori**: Duplikasi Kode UI
- **Detail Masalah**:
  - Ketiga layar membangun ulang struktur `InkWell` + `Container` berbingkai + lingkaran indikator huruf `String.fromCharCode(65 + index)` + teks opsi jawaban dengan variasi warna status yang nyaris identik namun memiliki sedikit perbedaan angka radius, ukuran lingkaran (28px vs 30px vs 31px), dan warna hex latar.

#### [M-03] Duplikasi Query Supabase pada `SupabaseAuthService` dan `SupabaseProgressService`
- **Lokasi**: `lib/services/auth_service.dart:33-62, 109-138` dan `lib/services/progress_service.dart:134-150, 192-209`
- **Kategori**: Duplikasi Kode Data Layer & Potensi Mismatch Skema
- **Detail Masalah**:
  - Pada `SupabaseAuthService`, logika query tabel `profiles` beserta konstruksi fallback nama dari `userMetadata` / potongan email ditulis dua kali secara identik di `currentProfile()` dan `signIn()`. Perlu dicatat juga bahwa query `.select('id, name, email, created_at')` (`36` dan `112`) meminta kolom `email` yang tidak tercantum pada spesifikasi tabel `profiles` di `docs/BACKEND_DESIGN.md:40-47`; jika kolom tersebut memang tidak ada di skema Supabase, query akan selalu gagal ke blok `catch (_)` di setiap proses login.
  - Pada `SupabaseProgressService`, query tabel `certificates` dan pemetaan manual ke objek `CertificateData` diduplikasi di `loadProgress()` (`134-150`) dan `getCertificate()` (`192-209`), serta keduanya melewati factory `CertificateData.fromJson` (`26-35`).

#### [M-04] Duplikasi Pola `RequireLogin.guard` dan Desain Parameter `onAuthenticatedAction` yang Mubazir
- **Lokasi**: `lib/widgets/auth/auth_gate.dart:200-256`, `lib/pages/app_shell.dart:102-114, 129-141`, dan `lib/pages/learn/lesson_screen.dart:78-90, 112-126, 157-171`
- **Kategori**: Duplikasi Alur Kontrol & Ergonomi API
- **Detail Masalah**:
  - Kelima pemanggil `RequireLogin.guard` memeriksa `if (!controller.isAuthenticated)` sendiri di luar guard, mengirim `isAuthenticated: false` dan `onAuthenticatedAction: () {}` kosong, lalu mengulang boilerplate `await controller.activateProfile(profile); if (mounted) _retryMethod();`.

#### [M-05] Wrapper Legacy `local_profile.dart`, `typedef LocalProfile`, dan Alias `learningModules` yang Memicu Bug
- **Lokasi**: `lib/models/local_profile.dart:1`, `lib/models/user_profile.dart:14-32, 49`, `lib/pages/auth/login_screen.dart:2, 6`, `lib/pages/auth/account_profile_screen.dart:4, 15-16, 24`, `lib/models/learning_module.dart:194`, dan `lib/pages/home/widgets/home_cards.dart:132`
- **Kategori**: Dead Code / Legacy Wrapper & Inkonsistensi Data
- **Detail Masalah**:
  - `lib/models/local_profile.dart` hanya berisi satu baris `export 'user_profile.dart';`, ditopang `typedef LocalProfile = UserProfile` dan `typedef LocalProfileCallback`. Penamaan ini menyesatkan karena profil kini sepenuhnya mewakili pengguna Supabase (`UserProfile`).
  - Metode serialisasi lama `UserProfile.storageId`, `toMap()`, dan `fromMap()` (`user_profile.dart:14-32`) tidak pernah dipanggil lagi di seluruh proyek.
  - Alias lama `learningModules` (`learning_module.dart:194`) masih dipakai di `ProgressCard` (`home_cards.dart:132`: `'$completedCount dari ${learningModules.length} modul selesai'`). Akibatnya, kartu progres di Beranda selalu menampilkan angka penyebut statis `5`, meskipun `HomePage` (`home_page.dart:44`) sudah menghitung `effectiveTotal` secara dinamis dari `AppController.totalModules`.

#### [M-06] Metode Kontrak Service/Repository Tidak Terpakai atau Dilewati Langsung oleh UI
- **Lokasi**: `lib/services/auth_service.dart:18, 166-172`, `lib/services/progress_service.dart:44, 51, 70, 192-209`, `lib/repositories/learning_repository.dart:15-17, 93-110`, `lib/models/quiz_question.dart:20-21, 42-55`
- **Kategori**: Dead Code & Bypassing Architecture Layer
- **Detail Masalah**:
  - `AuthService.authStateChanges()` sudah diimplementasikan tetapi tidak pernah didengarkan oleh `AppController`, sehingga kedaluwarsa sesi atau perubahan status auth eksternal tidak memicu pembaruan state UI.
  - `ProgressService.getCertificate()`, `LearningRepository.verifyCertificate()`, model `QuizAnswerSubmission`, getter alias `QuizQuestion.question` / `answers`, serta field `ProgressData.exploredTopics` tidak pernah digunakan di alur aplikasi (`lib/`). Untuk pengiriman kuis, `LessonScreen` (`180-185`) dan `QuizScreen` (`87-92`) justru merakit `Map<String, dynamic>` manual tanpa memanfaatkan `QuizAnswerSubmission.toJson()`.
  - `LearningRepository` sudah menyediakan `getExplorerTopics()` dan `getPlantingSteps()`, namun `ExplorePage` (`explore_page.dart:171, 190`), `MangroveScene` (`mangrove_scene.dart:67`), `ProgressPage` (`progress_page.dart:156`), dan `PlantingSequenceScreen` (`planting_sequence_screen.dart:25-28, 60-63`) mengabaikan repository dan langsung mengakses konstanta global `explorerTopics` serta `correctPlantingSteps`.

#### [M-07] Kebocoran Warna Hardcoded, Token `AppColors` Tumpang Tindih, dan `AppConstants.quizPassingScore` Mati
- **Lokasi**: `lib/core/constants/app_colors.dart:18-48`, `lib/core/constants/app_constants.dart:8`, serta 12 file widget UI
- **Kategori**: Konsistensi Design Token & Konstanta Domain
- **Detail Masalah**:
  - Terdapat lebih dari 20 penggunaan `Color(0x...)` langsung di luar `AppColors` dan `MangroveScenePainter`, tersebar di 12 file: `home_page.dart:184, 194`, `home_cards.dart:59, 118, 281`, `lesson_screen.dart:221, 289, 337, 406, 460, 463, 467, 494`, `learn_cards.dart:43`, `progress_cards.dart:82, 87, 153`, `quiz_result_screen.dart:151`, `quiz_screen.dart:375, 393, 408`, `refractometer_calibration_screen.dart:91-94`, `simulation_screen.dart:92, 113`, `auth_gate.dart:142, 144, 151, 165, 173`, `feedback_card.dart:19, 22`, dan `wide_button.dart:40`.
  - Di dalam `AppColors` sendiri terdapat fragmentasi warna permukaan hijau yang selisih nilainya sangat tipis tanpa peran semantik jelas (`surfaceGreen` `0xFFE4F0DA`, `surfaceGreenTint` `0xFFE5F0DB`, `surfaceCardGreen` `0xFFEAF1E3`, `surfaceCardAlt` `0xFFE8F0DF`).
  - `AppConstants.quizPassingScore` (`app_constants.dart:8`, bernilai `80`) tidak pernah direferensikan satu kali pun; angka literal `80` tetap ditulis langsung di `app_controller.dart:201`, `lesson_screen.dart:99`, dan `progress_page.dart:71, 76, 204`.

#### [M-08] Pemanggilan `Future` Tanpa `await` (*Fire-and-Forget*) dan Ketergantungan Flutter UI pada Model Domain
- **Lokasi**: `lib/controllers/app_controller.dart:269`, `lib/pages/app_shell.dart:91, 167, 183, 199`, `lib/models/explorer_topic.dart:1`, `lib/models/learning_module.dart:1`
- **Kategori**: Keandalan Asinkron & Kemurnian Model
- **Detail Masalah**:
  - `AppController.exploreTopic` (`269`) memanggil `_progressService.saveExploredTopic(id)` tanpa `await` maupun penanganan error, dan keempat callback simulasi di `AppShell` memanggil `controller.recordSimulation(...)` tanpa `await`.
  - `ExplorerTopic` dan `LearningModule` mengimpor `package:flutter/material.dart` semata-mata untuk properti `IconData`, sehingga model domain murni tidak dapat dipisahkan dari layer presentasi Flutter.

---

### 3.3 Prioritas Low

#### [L-01] Duplikasi Komponen Kecil: Header Brand, Kotak Takeaway, Format Tanggal, dan `InputDecoration`
- **Lokasi**:
  - Brand header: `lib/pages/home/home_page.dart:54-89`, `lib/pages/auth/account_form_screen.dart:101-135`, `lib/pages/auth/welcome_screen.dart:29-42`
  - Kotak takeaway `"Ingat poin ini"`: `lib/pages/learn/lesson_screen.dart:286-322` dan `334-368`
  - Pemformat tanggal `DD/MM/YYYY`: `lib/pages/auth/account_profile_screen.dart:63-67` (`_memberSince`) dan `lib/pages/progress/widgets/progress_cards.dart:240-244` (`certificateDate`)
  - Konfigurasi border `AuthTextField` vs `InputDecorationTheme`: `lib/pages/auth/widgets/auth_text_field.dart:39-66` vs `lib/core/theme/app_theme.dart:67-76`
  - Konfigurasi `NavigationBar` di `lib/pages/app_shell.dart:337-342` (`height: 64`) yang menimpa `navigationBarTheme` di `lib/core/theme/app_theme.dart:77-95` (`height: 68`)
- **Kategori**: Duplikasi Kode Minor

#### [L-02] Ekspresi Ternary Redundan, Parameter Widget Mati, dan Format Angka Dua Digit Manual
- **Lokasi**:
  - `lib/core/theme/app_theme.dart:92`: `states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w600` menghasilkan nilai identik di kedua cabang.
  - `lib/widgets/auth/auth_gate.dart:130, 134`: parameter `GuestBanner.onRegister` tidak pernah dipakai di dalam `build()`.
  - `lib/pages/learn/lesson_screen.dart:225, 278, 372`, `lib/pages/learn/widgets/learn_cards.dart:60`, dan `lib/pages/quiz/quiz_screen.dart:151, 351`: interpolasi `'0${index + 1}'` akan menghasilkan `'010'` untuk angka >= 10 (sebaiknya menggunakan `.toString().padLeft(2, '0')`).

#### [L-03] Pengelompokan Banyak Widget Publik dalam Satu File dan Re-export Bertingkat
- **Lokasi**: `lib/pages/home/widgets/home_cards.dart` (5 class widget), `lib/pages/progress/widgets/progress_cards.dart` (3 class widget + 1 fungsi), `lib/widgets/auth/auth_gate.dart` (4 class), serta `export` ulang di `lib/pages/home/home_page.dart:9-10`, `lib/pages/learn/learn_page.dart:10`, dan `lib/pages/progress/progress_page.dart:12-13`
- **Kategori**: Organisasi File

---

## 4. Evaluasi Konfigurasi Proyek & Kepatuhan Lint

### 4.1 Evaluasi `pubspec.yaml`
- **Constraint Dart SDK (`pubspec.yaml:7`)**: Nilai `sdk: '>=3.13.0 <4.0.0'` sangat ketat karena mewajibkan Dart 3.13+ (Flutter 3.44+). Seluruh kode sumber aplikasi saat ini sebenarnya kompatibel dengan fitur bahasa Dart 3.3/3.4 (penggunaan `abstract final class`, `abstract interface class`, dan `.withValues(alpha:)` dari Flutter 3.27+). Menjaga constraint terlalu tinggi dapat menghambat kompatibilitas mesin pengembang lain atau pipeline CI standar kecuali tim memang menyeragamkan SDK pada Flutter 3.47+.
- **Versi `flutter_lints` (`pubspec.yaml:19`)**: Masih tertahan di `^4.0.0`, sementara paket `flutter_lints` `6.0.0` sudah tersedia untuk SDK Dart 3.13.
- **Kebersihan Dependensi**: Sangat terjaga; hanya memuat 3 paket pihak ketiga yang benar-benar terpakai (`provider`, `shared_preferences`, `supabase_flutter`).

### 4.2 Evaluasi `analysis_options.yaml` & Kepatuhan Lint Rules
- **Konfigurasi Saat Ini (`analysis_options.yaml:1-10`)**:
  - Menyertakan `package:flutter_lints/flutter.yaml`, mengecualikan `build/**` dan `android/**`, serta mengaktifkan `prefer_const_constructors: true` dan `avoid_print: true`.
- **Kepatuhan Aktual**:
  - `prefer_const_constructors`: **Patuh 100%** (0 temuan).
  - `avoid_print`: **Patuh 100%** (0 pemanggilan `print()`; 12 titik log diagnostik telah memakai `debugPrint()`, meskipun format pesannya masih bercampur antara bahasa Inggris di `learning_repository.dart:41, 60, 87` dan bahasa Indonesia di `app_controller.dart` serta `progress_service.dart`).
  - `flutter_lints`: Menyisakan **4 info `prefer_initializing_formals`** pada `app_controller.dart` dan `login_screen.dart`.
- **Celah Aturan Analisis**:
  - Belum mengaktifkan mode bahasa ketat (`strict-casts`, `strict-inference`, `strict-raw-types`), sehingga beberapa casting `as List` dan `as Map` pada response JSON Supabase (`learning_repository.dart:35, 56, 83, 105` dan `progress_service.dart:106, 121, 170, 188, 214-215`) luput dari pemeriksaan tipe ketat.
  - Belum mengaktifkan aturan pencegah *fire-and-forget* async (`unawaited_futures` / `discarded_futures`) maupun aturan kebersihan kode seperti `prefer_final_locals`, `avoid_redundant_argument_values`, dan `directives_ordering`.

---

## 5. Rekomendasi Refactoring Phase 4

Rekomendasi di bawah difokuskan pada perbaikan bug nyata, pemecahan widget besar, dan perapian duplikasi tanpa merombak arsitektur `Provider` + `AppController` yang sudah berjalan. Pengerjaan disarankan bertahap agar setiap perubahan tetap mudah diverifikasi lewat test.

### Tahap 1: Pulihkan Baseline Test & Tutup Bug Fungsional
1. Pulihkan direktori Flutter SDK lokal agar `flutter test` kembali hijau sebelum menyentuh kode aplikasi, lalu bereskan 4 temuan `prefer_initializing_formals` di `app_controller.dart` dan `login_screen.dart` supaya `flutter analyze` bersih (0 issue).
2. Perbaiki alur login tamu di `progress_page.dart:43-66` dengan menghapus `Scaffold` bersarang dan meneruskan `UserProfile` dari `AuthGatePromptCard.onLoginSuccess` ke `AppController.activateProfile`.
3. Perbaiki tombol aksi di `lesson_screen.dart:563-580`: jika `widget.alreadyCompleted` bernilai `true`, tombol cukup melakukan `Navigator.pop()`; jika belum selesai dan modul memiliki kuis, pastikan status `_hasPassedModuleQuiz` ikut mengontrol perilaku tombol.
4. Perbarui teks prototipe lokal yang sudah tidak relevan di `account_form_screen.dart`, `account_profile_screen.dart`, dan `welcome_screen.dart`. Sekalian ganti `Navigator.push` antar-layar Login/Register menjadi `pushReplacement`, pindahkan pengambilan `AuthService` dari `didChangeDependencies` agar aman dari `LateInitializationError`, dan samakan batas panjang kata sandi antara validator form dan `AppErrorMapper`.

### Tahap 2: Pecah God Widgets & Ekstrak Komponen Berulang
1. Buat satu komponen bersama (misalnya `SelectableOptionTile` di `lib/widgets/common/`) untuk menggantikan kartu pilihan jawaban `A/B/C/D` yang saat ini diulang di `lesson_screen.dart`, `quiz_screen.dart`, dan `simulation_screen.dart`. Ekstrak juga potongan kecil yang sering berulang: `BrandHeader`, `TakeawayCalloutCard`, dan helper pemformat tanggal `DD/MM/YYYY`.
2. Pecah `lesson_screen.dart` (585 baris) menjadi sub-widget terpisah untuk bagian materi, bagian kuis modul, dan tombol aksi bawah. Bila memungkinkan, arahkan seluruh kuis modul (termasuk yang hanya 1 soal) ke `QuizScreen` agar `LessonScreen` tidak perlu memelihara mesin kuis kedua.
3. Pecah `quiz_screen.dart` (455 baris) dengan memisahkan state tampilan loading, error, soal kosong, dan kartu soal ke widget privat atau file pendamping di `pages/quiz/widgets/`, serta tambahkan validasi agar soal yang belum dijawab tidak diam-diam dikirim sebagai opsi `0`.
4. Sederhanakan `account_form_screen.dart` (346 baris) dengan memecah bagian header, kumpulan field input, dan footer agar percabangan `isRegister` lebih mudah dibaca.
5. Pecah `refractometer_calibration_screen.dart` (283 baris) dengan mengekstrak lensa instrumen (`RefractometerDial`) dan kartu slider (`CalibrationSliderCard`), lalu kumpulkan angka skenario (`35`, `32`, `-5..5`) sebagai konstanta di bagian atas file.
6. Rapikan `app_shell.dart` (368 baris) tanpa mengubah pola navigasinya secara drastis: cukup ekstrak helper navigasi/guard login yang berulang, perbaiki kondisi tampilan error `init()` pada baris `229`, dan gunakan `Selector` atau `context.select` secukupnya jika ingin mengurangi rebuild antar-tab.

### Tahap 3: Bersihkan Wrapper Lama, Duplikasi Service, & Konstanta
1. Hapus `lib/models/local_profile.dart`, `typedef LocalProfile`, `typedef LocalProfileCallback`, serta method lama yang tidak terpakai (`UserProfile.storageId`, `toMap`, `fromMap`), lalu ganti seluruh referensinya ke `UserProfile`.
2. Hapus alias `learningModules` di `learning_module.dart:194` dan teruskan `totalModules` dinamis dari `HomePage` ke `ProgressCard` (`home_cards.dart:132`).
3. Pakai `AppConstants.quizPassingScore` menggantikan angka literal `80`, gunakan `QuizAnswerSubmission.toJson()` saat mengirim jawaban kuis, dan tarik warna hex inline yang tersebar di 12 widget ke palet `AppColors` yang sudah ada.
4. Gabungkan duplikasi query profil di `SupabaseAuthService` (`currentProfile` dan `signIn`) ke satu helper privat (sekalian verifikasi kolom `email` pada tabel `profiles` terhadap skema Supabase), serta gabungkan duplikasi query sertifikat di `SupabaseProgressService` dengan memanfaatkan `CertificateData.fromJson`.
5. Tangani penumpukan `exploredTopics` saat `signOut()` secara sederhana (cukup tambahkan method penghapusan di `ProgressService` jika memang diinginkan reset saat keluar, tanpa perlu membuat service baru). Untuk hal yang lebih besar seperti menghapus barrel export `lib/main.dart`, mendengarkan `authStateChanges()`, atau memisahkan `IconData` dari `models/`, posisikan sebagai *nice-to-have* di luar prioritas utama Phase 4 agar tidak memicu perubahan masif pada file test dan struktur proyek.

### Tahap 4: Penyesuaian Ringan `analysis_options.yaml`
1. Setelah pembersihan di atas selesai, tambahkan aturan lint yang aman dan berdampak langsung seperti `unawaited_futures` dan `prefer_final_locals`, lalu pertimbangkan menaikkan `flutter_lints` secara bertahap. Pengaktifan mode ketat seperti `strict-casts` sebaiknya dilakukan belakangan per modul agar tidak langsung membanjiri analyzer dengan error parsing JSON.
