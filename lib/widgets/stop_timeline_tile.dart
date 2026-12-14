import 'package:material_ui/material_ui.dart';

import '../services/eta_calculator.dart';

/// Un arrêt dans la timeline : point, nom et heure estimée.
class StopTimelineTile extends StatelessWidget {
  final StopEta item;
  final bool isLast;

  const StopTimelineTile({super.key, required this.item, required this.isLast});

  static const _blue = Color(0xFF1E3A8A);
  static const _orange = Color(0xFFF97316);
  static const _grey = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    final passed = item.state == StopState.passed;
    final current = item.state == StopState.current;

    final color = passed ? _grey : (current ? _orange : _blue);
    final textColor = passed
        ? _grey
        : (current ? const Color(0xFFC2410C) : const Color(0xFF0F172A));

    final time = item.eta == null
        ? (passed ? 'Déjà passé' : '--:--')
        : EtaCalculator.formatHHmm(item.eta!);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Point + trait vertical
          SizedBox(
            width: 32,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: color,
                  child: current
                      ? const Icon(Icons.directions_bus,
                      size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 3, color: passed ? _grey : _blue),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Nom de l'arrêt
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.stop.stopOrder}. ${item.stop.name}',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '+${item.stop.minsFromPrev} min'
                        '${current ? ' · bus signalé ici' : ''}',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ),
          // Heure
          Text(
            time,
            style: TextStyle(
              color: color,
              fontSize: passed ? 12 : 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}