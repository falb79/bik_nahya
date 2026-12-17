import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/dhikr.dart';
import 'dhikr_card.dart';

/// The list of adhkar. It remembers the counts and whose turn it is.
class AdhkarTimeline extends StatefulWidget {
  final List<Dhikr> adhkar;

  const AdhkarTimeline({super.key, required this.adhkar});

  @override
  State<AdhkarTimeline> createState() => _AdhkarTimelineState();
}

class _AdhkarTimelineState extends State<AdhkarTimeline> {
  // Memory 1: how many times are left for each dhikr
  late List<int> remaining = widget.adhkar.map((d) => d.count).toList();

  // Memory 2: which card has the focus (-1 means all done)
  int focus = 0;

  bool get allDone => remaining.every((r) => r == 0);

  // Finds the next dhikr that is not finished yet, after [from].
  int _nextOpen(int from) {
    for (var k = 1; k <= remaining.length; k++) {
      final j = (from + k) % remaining.length;
      if (remaining[j] > 0) return j;
    }
    return -1;
  }

  void _tap(int i) {
    // A finished card does nothing
    if (remaining[i] == 0) return;

    // Tapping another card moves the focus to it
    if (i != focus) {
      setState(() => focus = i);
      return;
    }

    // Tapping the focused card counts one
    setState(() {
      remaining[i]--;
      if (remaining[i] == 0) {
        focus = _nextOpen(i);
      }
    });

    if (remaining[i] == 0) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _reset(int i) {
    setState(() {
      remaining[i] = widget.adhkar[i].count;
      focus = i;
    });
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < widget.adhkar.length; i++) ...[
          DhikrCard(
            dhikr: widget.adhkar[i],
            remaining: remaining[i],
            isFocused: i == focus,
            onTap: () => _tap(i),
            onLongPress: () => _reset(i),
          ),
          const SizedBox(height: 12),
        ],
        if (allDone)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'اكتمل نصف الشمس ☀️ تقبّل الله',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.plum,
              ),
            ),
          ),
      ],
    );
  }
}