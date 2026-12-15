# Fokusin (Flutter)

<img src="docs/icon.png" alt="Ikon Fokusin" width="96" align="right" />

Pomodoro + to-do + statistik fokus. Satu layar, tema gelap, jalan di Android,
web, dan desktop dari satu kode.

![Tampilan Fokusin](docs/screenshot.png)

## Jalankan

```powershell
cd D:\dev\projects\fokusin_flutter
flutter run -d chrome        # paling cepat, tanpa emulator
flutter run                  # ke HP / emulator Android
flutter build apk --debug    # bikin APK
```

File APK muncul di `build\app\outputs\flutter-apk\app-debug.apk`.

## Isi folder

```
lib/
├── main.dart                  titik masuk + MaterialApp
├── theme.dart                 palet warna & ThemeData
├── models/
│   ├── task.dart              Task + enum Priority, TimerMode, TaskFilter
│   ├── settings.dart          durasi & preferensi
│   └── daily_stats.dart       statistik harian
├── state/
│   └── app_state.dart         SEMUA logic + simpan/muat
├── services/
│   └── notification_service.dart  penjadwalan notifikasi ke OS
├── screens/
│   └── home_screen.dart       susunan halaman (responsif)
├── widgets/
│   ├── common.dart            SectionCard, GradientButton, Pill, Dot
│   ├── timer_card.dart
│   ├── tasks_card.dart
│   ├── stats_card.dart
│   └── settings_sheet.dart
└── utils/
    └── format.dart            formatClock(), todayKey()

assets/icon/                   sumber ikon aplikasi (PNG 1024px)
flutter_launcher_icons.yaml    konfigurasi generator ikon
```

## Alur data (pahami ini dulu)

```
aksi user
   ↓
AppState (ubah field)
   ↓
_save()  →  SharedPreferences (JSON)
   ↓
notifyListeners()
   ↓
ListenableBuilder  →  rebuild widget
```

Semua state ada di **satu** objek `AppState`. Tidak ada logic di widget selain
urusan tampilan. Kalau nanti menambah fitur, taruh logic-nya di `AppState`.

### Kenapa timer pakai `endAt`?

Kalau menyimpan `remaining` lalu menguranginya tiap detik, hitungan akan
melenceng begitu app di-background (HP membekukan timer). Jadi kita simpan
**waktu selesai** (`DateTime`), lalu hitung selisihnya. Hasilnya tetap akurat
walau app ditutup sebentar.

## Notifikasi sistem (bunyi walau app ditutup)

Kuncinya: **jangan** menunggu timer habis lalu memanggil "tampilkan notifikasi" —
kalau app ditutup, kode Dart kita ikut berhenti dan itu tidak akan pernah jalan.

Yang dipakai adalah **penjadwalan ke sistem operasi**:

```
tekan Mulai  →  zonedSchedule(endAt)      // titip jadwal ke Android
tekan Jeda / Reset / ganti mode  →  cancel()
```

Sistem (AlarmManager) yang membangunkan notifikasi tepat waktu. Aplikasi boleh
mati, reboot HP pun tetap dijadwalkan ulang lewat `ScheduledNotificationBootReceiver`.

Hal-hal yang mudah bikin gagal:

- **Izin runtime.** Android 13+ butuh `POST_NOTIFICATIONS`. Kita minta sekali saat
  `NotificationService.init()`.
- **Exact alarm.** Android 14 membatasi alarm presisi; manifest memakai
  `SCHEDULE_EXACT_ALARM`. Kalau ditolak, kode otomatis jatuh ke
  `inexactAllowWhileIdle` (muncul, tapi bisa bergeser beberapa menit).
- **Desugaring.** `flutter_local_notifications` v10+ mewajibkan
  `isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs` di
  `android/app/build.gradle.kts`. Tanpa itu build gagal.
- **Web** tidak mendukung `zonedSchedule`, jadi fitur ini dilewati (`kIsWeb`).
- **HP vivo / Xiaomi / Oppo suka "membunuh" alarm.** Sistem mereka mematikan
  aplikasi latar belakang untuk hemat baterai, sehingga notifikasi terjadwal bisa
  tidak muncul walau kodenya benar. Solusi di HP vivo: *Pengaturan → Aplikasi →
  Fokusin → Baterai → izinkan aktivitas latar belakang*, dan nyalakan
  *Autostart* kalau ada. Ini bukan bug aplikasi, ini kebijakan pabrikan.

Semua bisa dimatikan lewat switch **"Notifikasi sistem"** di Pengaturan. Kalau
dimatikan saat timer berjalan, jadwalnya langsung dibatalkan.

## Yang sudah jadi

- [x] Pomodoro: fokus / jeda pendek / jeda panjang
- [x] Durasi & interval bisa diatur (slider)
- [x] Auto-start sesi berikutnya
- [x] To-do: tambah, selesai, hapus (geser atau tombol), filter
- [x] Prioritas + urutan otomatis
- [x] Tugas aktif → dapat 🍅 tiap sesi selesai
- [x] Statistik harian (reset otomatis saat ganti hari)
- [x] Data tersimpan lokal
- [x] Responsif (HP & layar lebar)
- [x] Animasi halus, swipe-to-delete, snackbar "urungkan"
- [x] Notifikasi sistem terjadwal (bunyi walau app ditutup, termasuk setelah reboot)
- [x] Unit test kecil untuk `format.dart`

## Ide lanjutan (buat portfolio)

1. **Edit judul tugas** — tap dua kali → `TextField` inline.
2. **Tag / kategori** + filter.
3. **Grafik mingguan** — simpan statistik per tanggal, gambar dengan
   `CustomPainter` (tanpa library).
4. **Export / import JSON** — `share_plus` + `file_picker`.
5. **Tema terang/gelap** — `ThemeMode` + simpan pilihan.
6. **Backend + Postman** — pindahkan data ke API (Node/Express), uji endpoint
   di Postman, lalu sambungkan lewat `http`. Ini langkah besar berikutnya.
7. **Android TV** — Flutter bisa, tapi perlu `Focus`/`FocusTraversalGroup` dan
   navigasi D-pad (remote). Cocok kalau nanti mau balik ke ide app TV.
8. **CI + deploy web** — GitHub Actions → `flutter build web` → Netlify.
   Recruiter bisa langsung coba aplikasinya lewat link.

## Ikon aplikasi

![Varian ikon Fokusin](docs/icon-preview.png)

Ikon dibuat dari SVG (cincin timer gradien biru→hijau, tunas di celah atas,
monogram **F**), lalu dirender ke PNG 1024px di `assets/icon/`:

| File | Dipakai untuk |
|---|---|
| `app_icon.png` | ikon legacy Android + favicon/ikon web |
| `app_icon_background.png` | lapisan latar adaptive icon (Android 8+) |
| `app_icon_foreground.png` | lapisan depan adaptive icon (sudah diskalakan 72%) |
| `app_icon_monochrome.png` | ikon bertema Material You (Android 13+) |

Semua ukuran (mipmap mdpi–xxxhdpi, `mipmap-anydpi-v26/launcher_icon.xml`,
ikon web 192/512) dihasilkan otomatis oleh `flutter_launcher_icons`:

```powershell
dart run flutter_launcher_icons
```

Konfigurasinya ada di `flutter_launcher_icons.yaml`.

## Catatan

- Dibangun dan diuji dengan **Flutter 3.50.3 / Dart 3.14.3**.
- Android: `compileSdk = 37` di `android/app/build.gradle.kts` (syarat
  `flutter_local_notifications` 23), NDK `28.2.13676358` + build-tools `37.0.0`
  harus terpasang di SDK. Detail dan solusi error ada di `SETUP.md`.
- Material diimpor dari `package:material_ui/material_ui.dart`. Sejak Flutter
  3.47, `package:flutter/material.dart` sudah *deprecated* dan analyzer akan
  memberi peringatan. Kalau kamu memakai Flutter versi lama, ganti balik import
  tersebut ke `package:flutter/material.dart`.
- Status: `flutter analyze` → **No issues found**, `flutter test` → lulus,
  `flutter build web` → sukses.
- Alur build lengkap ada di `SETUP.md` (folder induk, `D:\dev`).
