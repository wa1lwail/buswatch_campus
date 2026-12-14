import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import 'status_badge.dart';

/// Carte d'une ligne sur l'écran d'accueil.
class LineCard extends StatelessWidget {
  final BusLine line;
  final int stopCount;
  final Report? lastReport;
  final VoidCallback onTap;

  const LineCard({
    super.key,
    required this.line,
    required this.stopCount,
    required this.lastReport,
    required this.onTap,
  });

  /// "#1E3A8A" -> Color
  static Color colorFromHex(String hex) =>
      Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

  @override
  Widget build(BuildContext context) {
    // Un signalement trop vieux n'est plus affiché.
    final age = lastReport == null
        ? null
        : DateTime.now().difference(lastReport!.createdAt);
    final isRecent = age != null && age <= EtaCalculator.recentWindow;

    final info = isRecent
        ? 'bus vu il y a ${age.inMinutes} min'
        : 'aucun signalement récent';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorFromHex(line.colorHex),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            line.code,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          line.name,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$stopCount arrêts · $info'),
        trailing: isRecent ? StatusBadge(status: lastReport!.status) : null,
      ),
    );
  }
}