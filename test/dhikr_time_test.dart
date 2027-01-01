import 'package:flutter_test/flutter_test.dart';
import 'package:bik_nahya/models/dhikr.dart';

void main() {
  test('less than a minute shows nothing', () {
    expect(Dhikr.timeLabel(59), null);
  });

  test('minutes are rounded with the right Arabic word', () {
    expect(Dhikr.timeLabel(60), 'حوالي دقيقة');
    expect(Dhikr.timeLabel(120), 'حوالي دقيقتين');
    expect(Dhikr.timeLabel(170), 'حوالي ٣ دقائق'); // 2.8 → 3
    expect(Dhikr.timeLabel(11 * 60), 'حوالي ١١ دقيقة');
  });

  test('100 times "سبحان الله وبحمده" takes about 3 minutes', () {
    // 3 words: 3 × 0.4 + 0.5 = 1.7 seconds each → 170 seconds
    expect(Dhikr.secondsFor('سُبْحَانَ اللهِ وَبِحَمْدِهِ', 100), 170);
  });
}
