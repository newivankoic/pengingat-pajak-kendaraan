import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Nomor polisi tampil sebagai plat putih berbingkai ganda.
class Plate extends StatelessWidget {
  const Plate(this.text, {super.key, this.size = PlateSize.small});
  final String text;
  final PlateSize size;

  @override
  Widget build(BuildContext context) {
    final big = size == PlateSize.large;
    return Semantics(
      label: 'Nomor polisi $text',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.all(big ? 3 : 2),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.ink, width: big ? 2 : 1.5),
          borderRadius: BorderRadius.circular(big ? 6 : 4),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: big ? 16 : 6, vertical: big ? 2 : 0),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.ink, width: 1),
            borderRadius: BorderRadius.circular(big ? 4 : 2),
          ),
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: kCondensed,
              fontWeight: FontWeight.w700,
              fontSize: big ? 40 : (size == PlateSize.medium ? 20 : 15),
              letterSpacing: big ? 2 : 1,
              height: 1.15,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

enum PlateSize { small, medium, large }
