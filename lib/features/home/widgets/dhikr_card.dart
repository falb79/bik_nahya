import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/dhikr.dart';
import '../../../services/font_size_service.dart';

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
              // Redraws by itself when the font size changes in settings
              ValueListenableBuilder<double>(
                valueListenable: FontSizeService.size,
                builder: (context, size, _) => Text(
                  dhikr.text,
                  // Quran: lines stretched edge to edge, like a mushaf page
                  textAlign:
                      dhikr.isQuran ? TextAlign.justify : TextAlign.start,
                  style: TextStyle(
                    // Quran verses: the font made for the Uthmani script
                    fontFamily: dhikr.isQuran ? 'AmiriQuran' : 'Amiri',
                    // The focused card uses the chosen size, the others ¾ of it
                    fontSize: isFocused ? size : size * 0.75,
                    height: dhikr.isQuran ? 2.0 : 1.9,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isDone
                        ? '✓ تم'
                        : [
                            'المتبقي ${Dhikr.labelFor(remaining)}',
                            // "· حوالي ٣ دقائق", only for long ones
                            if (dhikr.timeLeft(remaining) != null)
                              dhikr.timeLeft(remaining)!,
                          ].join(' · '),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isFocused ? FontWeight.w600 : FontWeight.normal,
                      color: isFocused ? AppColors.coral : AppColors.muted,
                    ),
                  ),
                  // ⓘ button: the source, grade and virtue in a sheet.
                  // A button inside the card wins the tap, so it doesn't count.
                  IconButton(
                    onPressed: () => _showDetails(context),
                    icon: const Icon(Icons.menu_book_rounded),
                    color: AppColors.muted,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'تفاصيل الذكر',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== The details sheet: grade, virtue, source and reference =====
  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grade and count as small chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (dhikr.grade.isNotEmpty)
                    _chip(dhikr.grade, const Color(0xFF3F7D5C)),
                  _chip(dhikr.countLabel, AppColors.coral),
                ],
              ),
              const SizedBox(height: 18),

              if (dhikr.virtue.isNotEmpty) ...[
                _label('الفضل'),
                Text(
                  '«${dhikr.virtue}»',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 19,
                    height: 1.8,
                    color: AppColors.plum,
                  ),
                ),
                const SizedBox(height: 18),
              ],

              if (dhikr.quranRef.isNotEmpty) ...[
                _label('الآيات'),
                Text(
                  dhikr.quranRef,
                  style: const TextStyle(fontSize: 15, color: AppColors.ink),
                ),
                const SizedBox(height: 18),
              ],

              if (dhikr.source.isNotEmpty) ...[
                _label('رواه'),
                Text(
                  dhikr.source,
                  style: const TextStyle(fontSize: 15, color: AppColors.ink),
                ),
                const SizedBox(height: 18),
              ],

              if (dhikr.reference.isNotEmpty) ...[
                _label('المصدر'),
                Text(
                  dhikr.reference,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                ),
                if (dhikr.url.isNotEmpty)
                  SelectableText(
                    dhikr.url,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}