import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/session_controller.dart';
import 'app_theme.dart';
import 'localized_text.dart';

/// Shortcuts that every screen uses.
///
///  - `context.tr('English', 'اردو')`  -> use INSIDE build() (rebuilds on language change)
///  - `context.trNow('English', 'اردو')` -> use INSIDE button callbacks (no rebuild needed)
extension TasklyContext on BuildContext {
  bool get isUr => Provider.of<SessionController>(this).isUr;
  bool get isUrNow => Provider.of<SessionController>(this, listen: false).isUr;

  String tr(String en, String ur) => isUr ? ur : en;
  String trNow(String en, String ur) => isUrNow ? ur : en;

  String loc(LocalizedText t) => t.of(isUr);
  String locNow(LocalizedText t) => t.of(isUrNow);

  /// One text style helper so every Text looks consistent.
  TextStyle ts(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
    FontStyle? fontStyle,
  }) {
    final urdu = isUr;
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height ?? (urdu ? 1.6 : null),
      fontStyle: urdu ? FontStyle.normal : fontStyle,
    );
  }
}

// ---------------------------------------------------------------------------
// Formatters (the backend sends raw numbers/dates, the UI formats them)
// ---------------------------------------------------------------------------

String formatMoney(num amount, {bool plus = false}) {
  final digits = amount.round().toString();
  final withCommas = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return 'Rs. $withCommas${plus ? '+' : ''}';
}

String greetingFor(DateTime now, bool isUr) {
  if (isUr) return 'السلام علیکم 👋';
  if (now.hour < 12) return 'Good Morning 👋';
  if (now.hour < 17) return 'Good Afternoon 👋';
  return 'Good Evening 👋';
}

/// "Today · 4:00 PM"  /  "آج · 4 بجے"
String formatSchedule(DateTime when, bool isUr) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(when.year, when.month, when.day);
  final diff = day.difference(today).inDays;

  final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
  final min = when.minute.toString().padLeft(2, '0');
  final ampm = when.hour >= 12 ? 'PM' : 'AM';

  if (isUr) {
    final dayWord = diff == 0 ? 'آج' : (diff == 1 ? 'کل' : '${when.day}/${when.month}');
    final time = when.minute == 0 ? '$hour12 بجے' : '$hour12:$min بجے';
    return '$dayWord · $time';
  }
  final dayWord = diff == 0 ? 'Today' : (diff == 1 ? 'Tomorrow' : '${when.day}/${when.month}');
  return '$dayWord · $hour12:$min $ampm';
}

bool isToday(DateTime when) {
  final now = DateTime.now();
  return when.year == now.year && when.month == now.month && when.day == now.day;
}

/// "02h 14m left"  /  "2 گھنٹے 14 منٹ باقی"
String formatTimeLeft(DateTime expiresAt, bool isUr) {
  final left = expiresAt.difference(DateTime.now());
  if (left.isNegative) return isUr ? 'میعاد ختم' : 'Expired';
  final h = left.inHours;
  final m = left.inMinutes % 60;
  if (isUr) return '$h گھنٹے $m منٹ باقی';
  return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m left';
}
