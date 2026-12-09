/// A piece of text that exists in English AND Urdu.
/// In the database this is two columns: `title_en` and `title_ur`.
class LocalizedText {
  final String en;
  final String ur;
  const LocalizedText({required this.en, this.ur = ''});

  /// Falls back to English if the Urdu text is missing.
  String of(bool isUrdu) => (isUrdu && ur.trim().isNotEmpty) ? ur : en;

  /// Reads `<key>_en` and `<key>_ur` from a backend row.
  factory LocalizedText.fromJson(Map<String, dynamic> json, String key) {
    return LocalizedText(
      en: (json['${key}_en'] ?? '').toString(),
      ur: (json['${key}_ur'] ?? '').toString(),
    );
  }
}
