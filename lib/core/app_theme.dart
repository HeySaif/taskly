import 'package:flutter/material.dart';

/// All colors in one place. Change here, the whole app changes.
class AppColors {
  static const cream = Color(0xFFFBF7F2);
  static const creamDeep = Color(0xFFF8F3EC);
  static const peachSoft = Color(0xFFFCEADB);
  static const peachMid = Color(0xFFF6D8BE);
  static const amberTop = Color(0xFFF7A141);
  static const amberBot = Color(0xFFDF741F);
  static const orange = amberBot;
  static const tealDeep = Color(0xFF0F3D3E);
  static const tealMid = Color(0xFF2E6F73);
  static const ink = Color(0xFF181412);
  static const muted = Color(0xFF78716C);
  static const faint = Color(0xFFA8A29E);
  static const success = Color(0xFF047857);
  static const successBg = Color(0xFFECFDF5);
  static const danger = Color(0xFFBE123C);
  static const dangerBg = Color(0xFFFFF1F2);
  static const stoneBg = Color(0xFFF5F5F4);
}

class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x1C784A22), blurRadius: 28, spreadRadius: -10, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0A181412), blurRadius: 6, spreadRadius: -1, offset: Offset(0, 2)),
  ];
  static const glossy = [
    BoxShadow(color: Color(0x85DF741F), blurRadius: 22, spreadRadius: -6, offset: Offset(0, 10)),
  ];
  static const teal = [
    BoxShadow(color: Color(0x6B0F3D3E), blurRadius: 22, spreadRadius: -6, offset: Offset(0, 10)),
  ];
  static const bar = [
    BoxShadow(color: Color(0x14784A22), blurRadius: 24, spreadRadius: -10, offset: Offset(0, -8)),
  ];
}

class AppGradients {
  static const glossy = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.amberTop, AppColors.amberBot],
  );
  static const teal = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A5658), AppColors.tealDeep],
  );
  static const promo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFCEADB), Color(0xFFF7D4B8)],
  );
  static const stage = RadialGradient(
    center: Alignment(0, -0.15),
    radius: 0.9,
    colors: [Color(0xFFFFFDF9), Color(0xFFFCEADB)],
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      surface: AppColors.cream,
    ),
  );
}
