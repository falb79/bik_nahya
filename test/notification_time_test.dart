import 'package:flutter_test/flutter_test.dart';
import 'package:bik_nahya/services/notification_service.dart';

void main() {
  test('morning times: from midnight to before noon', () {
    expect(NotificationService.isAllowed('morning', 0), true); // 12:00 ص
    expect(NotificationService.isAllowed('morning', 6 * 60), true);
    expect(NotificationService.isAllowed('morning', 12 * 60), false); // 12:00 م
  });

  test('evening times: from noon to before midnight', () {
    expect(NotificationService.isAllowed('evening', 12 * 60), true);
    expect(NotificationService.isAllowed('evening', 23 * 60 + 59), true);
    expect(NotificationService.isAllowed('evening', 11 * 60), false);
  });

  test('label shows Arabic 12-hour time', () {
    expect(NotificationService.label(6 * 60), '٦:٠٠ ص');
    expect(NotificationService.label(16 * 60 + 30), '٤:٣٠ م');
    expect(NotificationService.label(0), '١٢:٠٠ ص');
    expect(NotificationService.label(12 * 60), '١٢:٠٠ م');
  });
}
