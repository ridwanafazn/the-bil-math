import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Palet dingin ala Aletheia. Satu-satunya tempat warna mentah ditulis.
abstract final class C {
  static const primary = Color(0xFF2F4BD8);
  static const primaryDeep = Color(0xFF233BB8);
  static const tint = Color(0xFFEEF1FF);
  static const onPrimarySoft = Color(0xFFDDE3FF);
  static const ink = Color(0xFF101828);
  static const muted = Color(0xFF5B657A);
  static const surface = Color(0xFFF6F8FC);
  static const fill = Color(0xFFEEF2F7);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFE3E8F0);
  static const border = Color(0xFFCFD6E2);
  static const hadir = Color(0xFF087A6E);
  static const izin = Color(0xFF6941C6);
  static const sakit = Color(0xFFB54708);
  static const alpha = Color(0xFFB42318);
}

const ease = Curves.easeOutCubic;

Duration motion(BuildContext c, [int ms = 200]) =>
    MediaQuery.disableAnimationsOf(c)
    ? Duration.zero
    : Duration(milliseconds: ms);

const tabular = [FontFeature.tabularFigures()];

OutlineInputBorder _bingkai(Color warna, double tebal) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(99),
  borderSide: BorderSide(color: warna, width: tebal),
);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.primary).copyWith(
    primary: C.primary,
    onPrimary: Colors.white,
    secondaryContainer: C.tint,
    onSecondaryContainer: C.primaryDeep,
    surface: C.surface,
    onSurface: C.ink,
    onSurfaceVariant: C.muted,
    surfaceContainer: C.card,
    outline: C.muted,
    outlineVariant: C.line,
    error: C.alpha,
  );
  const tombol = TextStyle(
    fontFamily: 'Figtree',
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Figtree',
    // Figtree tidak butuh jarak huruf tambahan bawaan Material.
    typography: Typography.material2021(
      englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
    ),
    scaffoldBackgroundColor: C.surface,
    // Setiap sentuhan terlihat: riak halus, dan pindah layar geser dari kanan.
    splashFactory: InkRipple.splashFactory,
    splashColor: C.primary.withValues(alpha: .12),
    highlightColor: C.ink.withValues(alpha: .05),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values)
          p: const CupertinoPageTransitionsBuilder(),
      },
    ),
    cupertinoOverrideTheme: const CupertinoThemeData(
      primaryColor: C.primary,
      textTheme: CupertinoTextThemeData(
        textStyle: TextStyle(fontFamily: 'Figtree', color: C.ink, fontSize: 14),
        tabLabelTextStyle: TextStyle(
          fontFamily: 'Figtree',
          color: C.muted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 46),
        shape: const StadiumBorder(),
        textStyle: tombol,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 46),
        shape: const StadiumBorder(),
        side: const BorderSide(color: C.border),
        textStyle: tombol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: tombol),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      filled: true,
      fillColor: C.surface,
      errorStyle: const TextStyle(fontSize: 11),
      enabledBorder: _bingkai(C.border, 1),
      focusedBorder: _bingkai(C.primary, 2),
      errorBorder: _bingkai(C.alpha, 1),
      focusedErrorBorder: _bingkai(C.alpha, 2),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: C.line, space: 1, thickness: 1),
  );
}

/// Kolom beberapa baris: sudut biasa, bukan pil.
InputDecoration kolomKotak({String? petunjuk}) {
  OutlineInputBorder bingkai(Color warna, double tebal) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: warna, width: tebal),
  );
  return InputDecoration(
    hintText: petunjuk,
    fillColor: C.card,
    enabledBorder: bingkai(C.border, 1),
    focusedBorder: bingkai(C.primary, 2),
  );
}
