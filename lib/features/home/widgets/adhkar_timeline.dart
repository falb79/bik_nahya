import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/dhikr.dart';
import 'dhikr_card.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_service.dart';
import '../../../services/period_service.dart';

/// The list of adhkar. It remembers the counts and whose turn it is.
class AdhkarTimeline extends StatefulWidget {
  final List<Dhikr> adhkar;
  final String period; // 'morning' أو 'evening'
  final VoidCallback onCompleted; // tell the parent: this period is done

  const AdhkarTimeline({
    super.key,
    required this.adhkar,
    required this.period,
    required this.onCompleted,
  });

  @override
  State<AdhkarTimeline> createState() => _AdhkarTimelineState();
}

class _AdhkarTimelineState extends State<AdhkarTimeline> {
  // Memory 1: how many times are left for each dhikr
  late List<int> remaining = widget.adhkar.map((d) => d.count).toList();

  // Memory 2: which card has the focus (-1 means all done)
  int focus = 0;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  // Brings back today's counts when the app opens
  Future<void> _loadSaved() async {
    final saved = await StorageService.loadProgress(widget.period);
    // The user may have switched period while we were reading
    if (!mounted || saved.isEmpty) return;

    setState(() {
      for (var i = 0; i < widget.adhkar.length; i++) {
        final id = widget.adhkar[i].id;
        if (saved.containsKey(id)) {
          remaining[i] = saved[id]!;
        }
      }
      // Focus on the first dhikr that is not finished yet
      focus = remaining.indexWhere((r) => r > 0);
    });
  }

  // Saves today's counts
  void _save() {
    // 1. An empty map: id -> how many are left
    final progress = <String, int>{};

    // 2. Fill it: one line for each dhikr
    for (var i = 0; i < widget.adhkar.length; i++) {
      progress[widget.adhkar[i].id] = remaining[i];
    }

    // 3. Put it in the drawer
    StorageService.saveProgress(widget.period, progress);
  }

  bool get allDone => remaining.every((r) => r == 0);
  bool get isMorning => widget.period == 'morning';

  // Is now the time of this period? (morning 12am-12pm, evening 12pm-12am)
  bool get isCountingTime => widget.period == PeriodService.current();

  // The small line under the title
  String get hint {
    if (isCountingTime) {
      return isMorning
          ? 'أفضل وقت لأذكار الصباح: بعد الفجر'
          : 'أفضل وقت لأذكار المساء: بعد العصر';
    }
    return isMorning
        ? 'قراءتك الآن لن تُحسب في تتبّعك، لأنها خارج وقت أذكار الصباح'
        : 'قراءتك الآن لن تُحسب في تتبّعك، لأنها خارج وقت أذكار المساء';
  }

  //  كم ذكر خلص؟
  int get doneCount => remaining.where((r) => r == 0).length;

  // ✏️ النسبة من 0 إلى 1
  double get progress =>
      widget.adhkar.length == 0 ? 0 : doneCount / widget.adhkar.length;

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

    // Counted only in its own time
    if (allDone && isCountingTime) {
      _complete();
    }
    _save();
  }

  // Saves the half circle, then tells the parent to redraw the week row
  Future<void> _complete() async {
    await StreakService.markDone(widget.period);
    widget.onCompleted();
  }

  // Has the user counted anything yet?
  bool get hasProgress {
    for (var i = 0; i < remaining.length; i++) {
      if (remaining[i] != widget.adhkar[i].count) return true;
    }
    return false;
  }

  // ↻ Puts every counter back to the start (asks first).
  // The half circle stays: what was completed in its time is kept.
  Future<void> _resetAll() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('هل تريد البدء من جديد؟'),
        content: const Text(
          'ستعود جميع العدادات إلى بدايتها، وإن كنت أتممتها اليوم فسيبقى إتمامك محسوباً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ابدأ من جديد'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    setState(() {
      remaining = widget.adhkar.map((d) => d.count).toList();
      focus = 0;
    });
    HapticFeedback.heavyImpact();
    _save();
  }

  void _reset(int i) {
    setState(() {
      remaining[i] = widget.adhkar[i].count;
      focus = i;
    });
    HapticFeedback.heavyImpact();
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===== Title: "أذكار الصباح" and "٢ من ٧" =====
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                isMorning ? 'أذكار الصباح' : 'أذكار المساء',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isMorning ? AppColors.ink : Colors.white,
                ),
              ),
            ),
            Row(
              children: [
                // ↻ only after counting something
                if (hasProgress)
                  IconButton(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh_rounded),
                    color: isMorning ? AppColors.plum : Colors.white70,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'تصفير العدادات',
                  ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'أتممت ${doneCount} من ${widget.adhkar.length}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.plum,
                ),
              ),
            ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),

        // ===== Best time, or "not counted now" =====
        Text(
          hint,
          style: TextStyle(
            fontSize: 12,
            color: isMorning ? AppColors.muted : Colors.white70,
          ),
        ),
        const SizedBox(height: 16),

        // ===== The progress line beside the cards =====
        Stack(
          children: [
            // Layer 1: the line (on the start side = right in Arabic)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.plum.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.topCenter,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 500),
                  heightFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.peach, AppColors.coral],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),

            // Layer 2: the cards, with space for the line
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 18),
              child: Column(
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
                ],
              ),
            ),
          ],
        ),

        if (allDone)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                isMorning
                    ? 'أتممت أذكار الصباح ☀️\nحفظك الله في يومك'
                    : 'أتممت أذكار المساء 🌙\nحفظك الله في ليلتك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isMorning ? AppColors.plum : AppColors.moon,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
