class Dhikr {
  final String text;
  final int count;
  final String source;

  Dhikr({required this.text, required this.count, required this.source});

  String get countLabel {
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
}
