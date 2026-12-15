import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/dhikr.dart';

// DhikrCard (القالب)
//  └ Container (صندوق أبيض، زوايا مدورة، ظل)
//     └ Column (تحت بعض)
//        ├ Text: نص الذكر
//        ├ SizedBox: مسافة
//        └ Row (جنب بعض)
//           ├ Text: "3 مرات"
//           └ Text: "رواه مسلم"

/// One dhikr shown as a white card.
class DhikrCard extends StatelessWidget {
  final Dhikr dhikr;

  const DhikrCard({super.key, required this.dhikr});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.plum.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dhikr.text,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 20,
              height: 1.9,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dhikr.countLabel,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              Text(
                dhikr.source,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
