import 'package:intl/intl.dart';

import '../models/bus_stop.dart';
import '../models/report.dart';

/// État d'un arrêt par rapport à la position estimée du bus.
enum StopState { passed, current, upcoming, unknown }

/// Un arrêt + son état + l'heure d'arrivée estimée (null si inconnue).
class StopEta {
  final BusStop stop;
  final StopState state;
  final DateTime? eta;

  const StopEta({required this.stop, required this.state, this.eta});

  @override
  String toString() => 'StopEta(${stop.name}, $state, $eta)';
}

/// Calcul des ETA à partir du dernier signalement. Dart pur (pas de SQLite),
/// donc testable unitairement.
class EtaCalculator {
  EtaCalculator._();

  /// Au-delà de cette durée, un signalement est trop vieux pour être fiable.
  static const recentWindow = Duration(minutes: 60);

  static List<StopEta> compute(
    List<BusStop> stops,
    Report? last, {
    DateTime? now,
  }) {
    final sorted = [...stops]..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    final current = now ?? DateTime.now();

    List<StopEta> allUnknown() => [
          for (final s in sorted) StopEta(stop: s, state: StopState.unknown),
        ];

    if (last == null || current.difference(last.createdAt) > recentWindow) {
      return allUnknown();
    }

    // Arrêt signalé : on cherche son stopOrder (k) dans la liste.
    final reported = sorted.where((s) => s.id == last.stopId);
    if (reported.isEmpty) return allUnknown();
    final k = reported.first.stopOrder;
    final isPanne = last.status == Report.statusPanne;

    final result = <StopEta>[];
    var cumulMinutes = 0;
    for (final s in sorted) {
      if (s.stopOrder < k) {
        result.add(StopEta(stop: s, state: StopState.passed));
      } else if (s.stopOrder == k) {
        result.add(StopEta(stop: s, state: StopState.current, eta: last.createdAt));
      } else {
        // Somme des minsFromPrev des arrêts k+1..order.
        cumulMinutes += s.minsFromPrev;
        result.add(StopEta(
          stop: s,
          state: StopState.upcoming,
          eta: isPanne ? null : last.createdAt.add(Duration(minutes: cumulMinutes)),
        ));
      }
    }
    return result;
  }

  /// Formate une heure en "HH:mm" (ex. 08:16).
  static String formatHHmm(DateTime t) => DateFormat('HH:mm').format(t);
}
