class Dhikr {
  final String id;
  final String text;
  final int count;
  final String source;

  Dhikr({
    required this.id,
    required this.text,
    required this.count,
    required this.source,
  });

  // Builds a Dhikr from one item of the JSON file.
  factory Dhikr.fromJson(Map<String, dynamic> json) {
    return Dhikr(
      id: json['id'] as String,
      text: json['text'] as String,
      count: json['count'] as int,
      source: json['source'] as String,
    );
  }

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
