# Fokusin (Flutter)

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
- [x] Unit test kecil untuk `format.dart`

## Ide lanjutan (buat portfolio)

1. **Notifikasi asli** — paket `flutter_local_notifications`, tampil walau app
   ditutup.
2. **Edit judul tugas** — tap dua kali → `TextField` inline.
3. **Tag / kategori** + filter.
4. **Grafik mingguan** — simpan statistik per tanggal, gambar dengan
   `CustomPainter` (tanpa library).
5. **Export / import JSON** — `share_plus` + `file_picker`.
6. **Tema terang/gelap** — `ThemeMode` + simpan pilihan.
7. **Backend + Postman** — pindahkan data ke API (Node/Express), uji endpoint
   di Postman, lalu sambungkan lewat `http`. Ini langkah besar berikutnya.
8. **Android TV** — Flutter bisa, tapi perlu `Focus`/`FocusTraversalGroup` dan
   navigasi D-pad (remote). Cocok kalau nanti mau balik ke ide app TV.
9. **CI + deploy web** — GitHub Actions → `flutter build web` → Netlify.
   Recruiter bisa langsung coba aplikasinya lewat link.

## Catatan

- Dibangun dan diuji dengan **Flutter 3.50.3 / Dart 3.14.3**.
- Material diimpor dari `package:material_ui/material_ui.dart`. Sejak Flutter
  3.47, `package:flutter/material.dart` sudah *deprecated* dan analyzer akan
  memberi peringatan. Kalau kamu memakai Flutter versi lama, ganti balik import
  tersebut ke `package:flutter/material.dart`.
- Status: `flutter analyze` → **No issues found**, `flutter test` → lulus,
  `flutter build web` → sukses.
- Alur build lengkap ada di `SETUP.md` (folder induk, `D:\dev`).
