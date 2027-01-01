import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// A time picker that only shows allowed times:
/// morning = 12:00 ص → 11:55 ص, evening = 12:00 م → 11:55 م.
/// Returns the chosen time in minutes after midnight, or null if closed.
Future<int?> showTimeWheelSheet({
  required BuildContext context,
  required bool isMorning, // which period the reminder is for
  required bool darkTheme, // the settings screen colors
  required int initialMinutes,
}) {
  // Hours in the wheel: 12, 1, 2 … 11 (index 0 = 12)
  final base = isMorning ? 0 : 12;
  var hourIndex = ((initialMinutes ~/ 60) - base).clamp(0, 11);
  var minuteIndex = (initialMinutes % 60) ~/ 5; // steps of 5 minutes

  final background = darkTheme ? const Color(0xFF1F1838) : AppColors.cream;
  final text = darkTheme ? const Color(0xFFEEF1F6) : AppColors.ink;
  final muted = darkTheme ? const Color(0xFFAEB4CC) : AppColors.muted;
  final accent = darkTheme ? AppColors.moonGlow : AppColors.coral;

  String ar(String s) => s.replaceAllMapped(
        RegExp('[0-9]'),
        (d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d[0]!)],
      );

  Widget wheel({
    required int count,
    required int initial,
    required String Function(int) label,
    required void Function(int) onChanged,
  }) {
    return SizedBox(
      width: 80,
      height: 180,
      child: CupertinoPicker(
        itemExtent: 44,
        scrollController: FixedExtentScrollController(initialItem: initial),
        selectionOverlay: Container(
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onSelectedItemChanged: onChanged,
        children: [
          for (var i = 0; i < count; i++)
            Center(
              child: Text(
                label(i),
                style: TextStyle(fontSize: 26, color: text),
              ),
            ),
        ],
      ),
    );
  }

  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isMorning ? 'وقت تنبيه أذكار الصباح' : 'وقت تنبيه أذكار المساء',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: text,
              ),
            ),
            const SizedBox(height: 8),
            // Time is read left to right: hour : minute  ص/م
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  wheel(
                    count: 12,
                    initial: hourIndex,
                    label: (i) => ar(i == 0 ? '12' : '$i'),
                    onChanged: (i) => hourIndex = i,
                  ),
                  Text(':', style: TextStyle(fontSize: 26, color: text)),
                  wheel(
                    count: 12,
                    initial: minuteIndex,
                    label: (i) => ar((i * 5).toString().padLeft(2, '0')),
                    onChanged: (i) => minuteIndex = i,
                  ),
                  const SizedBox(width: 12),
                  // Fixed: the user can't pick the other period
                  Text(
                    isMorning ? 'ص' : 'م',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor:
                          darkTheme ? AppColors.nightGround : Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.pop(
                      context,
                      (base + hourIndex) * 60 + minuteIndex * 5,
                    ),
                    child: const Text('حفظ'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: muted,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
