import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const seed = Color(0xFF2E7D57);
  static const primary = Color(0xFF2E7D57);
  static const primaryDark = Color(0xFF1F5B3F);
  static const primaryDeep = Color(0xFF163726);
  static const primarySoft = Color(0xFFDFF2E5);
  static const primaryWash = Color(0xFFF1F8F3);
  static const primaryGlow = Color(0xFFBEE3C6);

  static const secondary = Color(0xFF6E9479);
  static const secondarySoft = Color(0xFFE6EFE9);
  static const accent = Color(0xFFD9EBDD);

  static const background = Color(0xFFF4F7F2);
  static const backgroundMuted = Color(0xFFF9FBF8);
  static const surface = Color(0xFFFEFFFD);
  static const surfaceMuted = Color(0xFFF7FAF6);
  static const surfaceRaised = Colors.white;
  static const surfaceTint = Color(0xFFF2F7F2);
  static const surfaceDark = Color(0xFF183325);

  static const textPrimary = Color(0xFF18261D);
  static const textSecondary = Color(0xFF5B6E61);
  static const textMuted = Color(0xFF819184);
  static const textOnDark = Color(0xFFF8FCF8);

  static const outline = Color(0xFFD9E5DA);
  static const outlineVariant = Color(0xFFE7EEE7);

  static const success = Color(0xFF1F7A45);
  static const successSoft = Color(0xFFE9F7EE);
  static const warning = Color(0xFFB86A00);
  static const warningSoft = Color(0xFFFFF1DB);
  static const error = Color(0xFFB42318);
  static const errorSoft = Color(0xFFFFEEEA);
  static const info = Color(0xFF2E6FBB);

  static const snackBar = Color(0xFF15231A);
  static const shadow = Color(0x12142018);
  static const shadowStrong = Color(0x1D142018);
}

class AppGradients {
  const AppGradients._();

  static const page = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF8FBF7),
      Color(0xFFF3F7F2),
      Color(0xFFF5F7F3),
    ],
    stops: [0, 0.38, 1],
  );

  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E4A33),
      Color(0xFF2E7D57),
      Color(0xFF76A381),
    ],
    stops: [0, 0.56, 1],
  );

  static const softHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF6FBF7),
      Color(0xFFEAF5ED),
      Color(0xFFF8FBF8),
    ],
  );

  static const surface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFF8FBF7),
    ],
  );
}

class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
}

class AppRadii {
  const AppRadii._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;

  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius button = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius card = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius cardLarge = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
}

class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A142018),
      blurRadius: 14,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x10142018),
      blurRadius: 22,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> glow = [
    BoxShadow(
      color: Color(0x148BB89B),
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
  ];
}
