class Dhikr {
  final String id;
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
      return ("مرتين");
    } else if (count > 10) {
      return ("$count مرة");
    } else {
      return ("$count مرات");
    }
  }

  String get countLabel => labelFor(count);
}
