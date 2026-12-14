import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {

    Color backgroundColor;
    Color textColor;

    switch (status.toUpperCase()) {

      case 'PASSAGE':
        backgroundColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF15803D);
        break;

      case 'COMPLET':
        backgroundColor = const Color(0xFFFFEDD5);
        textColor = const Color(0xFFC2410C);
        break;

      case 'RETARD':
        backgroundColor = const Color(0xFFFEF9C3);
        textColor = const Color(0xFFA16207);
        break;

      case 'PANNE':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFB91C1C);
        break;

      default:
        backgroundColor = Colors.grey.shade200;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}