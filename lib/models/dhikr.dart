class Dhikr {
  final String id;
  final String title; // short name for the أذكاري list
  final String text;
  final int count;
  final String source; // who narrated it, e.g. "مسلم"
  final bool isCore; // true = أساسي, false = اختياري
  final String grade; // e.g. "صحيح" or "حسن"
  final String virtue; // its reward, shown later in the ⓘ sheet
  final String reference; // where the text came from (IslamHouse condition)
  final String url; // link to that source
  final bool isQuran; // Quran verses use the Amiri Quran font
  final String quranRef; // e.g. "البقرة ٢٥٥"

  Dhikr({
    required this.id,
    required this.title,
    required this.text,
    required this.count,
    required this.source,
    required this.isCore,
    required this.grade,
    required this.virtue,
    required this.reference,
    required this.url,
    required this.isQuran,
    required this.quranRef,
  });

  // Builds a Dhikr from one item of the JSON file.
  // "?? ''" = if a field is missing, use an empty value instead of crashing.
  factory Dhikr.fromJson(Map<String, dynamic> json) {
    return Dhikr(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      text: json['text'] as String,
      count: json['count'] as int,
      source: json['source'] as String? ?? '',
      isCore: json['core'] as bool? ?? true,
      grade: json['grade'] as String? ?? '',
      virtue: json['virtue'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      url: json['url'] as String? ?? '',
      isQuran: json['quran'] as bool? ?? false,
      quranRef: json['quranRef'] as String? ?? '',
    );
  }

  // A text in [brackets] is still waiting to be copied (Quran from tanzil.net)
  bool get isPlaceholder => text.startsWith('[');

  static String labelFor(int count) {
    if (count == 1) {
      return ("مرة واحدة");
    } else if (count == 2) {
      return ("مرتان");
    } else if (count > 10) {
      return ("$count مرة");
    } else {
      return ("$count مرات");
    }
  }

  String get countLabel => labelFor(count);

  // ===== Estimated time (for long adhkar like 100 times) =====

  /// About 0.4 s per word, plus 0.5 s to breathe, times the repetitions.
  static int secondsFor(String text, int times) {
    final words = text.trim().split(RegExp(r'\s+')).length;
    return (times * (words * 0.4 + 0.5)).round();
  }

  /// 170 → "حوالي ٣ دقائق". Under a minute → null (nothing shown).
  static String? timeLabel(int seconds) {
    if (seconds < 60) return null;
    final m = (seconds / 60).round();
    final ar = m.toString().replaceAllMapped(
          RegExp('[0-9]'),
          (d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d[0]!)],
        );
    if (m == 1) return 'حوالي دقيقة';
    if (m == 2) return 'حوالي دقيقتين';
    if (m <= 10) return 'حوالي $ar دقائق';
    return 'حوالي $ar دقيقة';
  }

  /// How long the times that are left will take, or null if short.
  String? timeLeft(int remaining) => timeLabel(secondsFor(text, remaining));
}
