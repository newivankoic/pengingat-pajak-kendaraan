import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message, this.showPlate = false});
  final String title;
  final String message;
  final bool showPlate;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPlate) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.ink3, width: 1.5, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'B  ····  ···',
                style: TextStyle(
                  fontFamily: kCondensed,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink3,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: kCondensed, fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ink2, fontSize: 14),
          ),
        ],
      ),
    ),
  );
}
