import 'package:material_ui/material_ui.dart';

// ------------------------------------------------------------
// Palet warna. Semua widget mengambil warna dari sini supaya
// tema gampang diganti di satu tempat.
// ------------------------------------------------------------
const Color kBg = Color(0xFF0E1016);
const Color kSurface = Color(0xFF161A23);
const Color kSurface2 = Color(0xFF1D222E);
const Color kBorder = Color(0xFF262C3A);
const Color kAccent = Color(0xFF6C8CFF);
const Color kAccent2 = Color(0xFF38D39F);
const Color kDanger = Color(0xFFFF6B6B);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kAccent,
    brightness: Brightness.dark,
  ).copyWith(
    surface: kSurface,
    primary: kAccent,
    secondary: kAccent2,
    error: kDanger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBg,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kSurface2,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: kAccent),
    dividerColor: kBorder,
  );
}

/// Gradien latar belakang halaman.
const BoxDecoration kPageBackground = BoxDecoration(
  gradient: RadialGradient(
    center: Alignment(-0.7, -1.1),
    radius: 1.5,
    colors: [Color(0xFF1B2340), kBg],
  ),
);
