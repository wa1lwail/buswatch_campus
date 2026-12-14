import 'package:material_ui/material_ui.dart';

import '../models/report.dart';

/// Petit badge coloré : PASSAGE, COMPLET, RETARD ou PANNE.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color background, Color text) = switch (status) {
      Report.statusPassage => (const Color(0xFFDCFCE7), const Color(0xFF166534)),
      Report.statusComplet => (const Color(0xFFFFEDD5), const Color(0xFF9A3412)),
      Report.statusRetard => (const Color(0xFFFEF9C3), const Color(0xFF854D0E)),
      Report.statusPanne => (const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
      _ => (const Color(0xFFE2E8F0), const Color(0xFF334155)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
