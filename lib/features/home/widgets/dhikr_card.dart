import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/dhikr.dart';

/// One dhikr card. It only shows what its parent gives it.
class DhikrCard extends StatelessWidget {
  final Dhikr dhikr;
  final int remaining;          // how many times are left
  final bool isFocused;         // is it this card's turn?
  final VoidCallback onTap;     // tell the parent: I was tapped
  final VoidCallback onLongPress; // tell the parent: reset me

  const DhikrCard({
    super.key,
    required this.dhikr,
    required this.remaining,
    required this.isFocused,
    required this.onTap,
    required this.onLongPress,
  });

  bool get isDone => remaining == 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 350),
        opacity: isDone ? 0.55 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          width: double.infinity,
          padding: EdgeInsets.all(isFocused ? 22 : 16),
          decoration: BoxDecoration(
            color: isDone ? AppColors.cream : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isFocused ? AppColors.coral : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.plum.withValues(alpha: isFocused ? 0.18 : 0.06),
                blurRadius: isFocused ? 24 : 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dhikr.text,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: isFocused ? 24 : 18,
                  height: 1.9,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isDone ? '✓ تم' : 'متبقي ${Dhikr.labelFor(remaining)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isFocused ? FontWeight.w600 : FontWeight.normal,
                      color: isFocused ? AppColors.coral : AppColors.muted,
                    ),
                  ),
                  Text(
                    dhikr.source,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}