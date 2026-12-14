import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Ligne L1 du cahier des charges.
  const stops = [
    BusStop(id: 1, lineId: 1, name: 'Gare Routière', stopOrder: 1, minsFromPrev: 0),
    BusStop(id: 2, lineId: 1, name: 'Centre-Ville', stopOrder: 2, minsFromPrev: 5),
    BusStop(id: 3, lineId: 1, name: 'Bibliothèque', stopOrder: 3, minsFromPrev: 6),
    BusStop(id: 4, lineId: 1, name: 'Cité Universitaire', stopOrder: 4, minsFromPrev: 8),
    BusStop(id: 5, lineId: 1, name: 'Faculté', stopOrder: 5, minsFromPrev: 4),
  ];

  final at0810 = DateTime(2026, 12, 14, 8, 10);

  Report reportAtCentreVille({String status = Report.statusPassage}) => Report(
        lineId: 1,
        stopId: 2,
        status: status,
        crowdLevel: 2,
        createdAt: at0810,
      );

  test('exemple cahier : report Centre-Ville 08:10', () {
    final res = EtaCalculator.compute(
      stops,
      reportAtCentreVille(),
      now: DateTime(2026, 12, 14, 8, 12),
    );

    expect(res.map((e) => e.state).toList(), [
      StopState.passed,
      StopState.current,
      StopState.upcoming,
      StopState.upcoming,
      StopState.upcoming,
    ]);
    expect(res[0].eta, isNull); // Gare = passed
    expect(EtaCalculator.formatHHmm(res[1].eta!), '08:10');
    expect(EtaCalculator.formatHHmm(res[2].eta!), '08:16'); // Bibliothèque
    expect(EtaCalculator.formatHHmm(res[3].eta!), '08:24'); // Cité U
    expect(EtaCalculator.formatHHmm(res[4].eta!), '08:28'); // Faculté
  });

  test('arrêts non triés en entrée : résultat trié par stopOrder', () {
    final res = EtaCalculator.compute(
      stops.reversed.toList(),
      reportAtCentreVille(),
      now: at0810,
    );
    expect(res.map((e) => e.stop.stopOrder).toList(), [1, 2, 3, 4, 5]);
    expect(EtaCalculator.formatHHmm(res[4].eta!), '08:28');
  });

  test('report de plus de 60 min : tout unknown', () {
    final res = EtaCalculator.compute(
      stops,
      reportAtCentreVille(),
      now: at0810.add(const Duration(minutes: 61)),
    );
    expect(res.every((e) => e.state == StopState.unknown), isTrue);
    expect(res.every((e) => e.eta == null), isTrue);
  });

  test('report pile à 60 min : encore valide', () {
    final res = EtaCalculator.compute(
      stops,
      reportAtCentreVille(),
      now: at0810.add(const Duration(minutes: 60)),
    );
    expect(res[1].state, StopState.current);
  });

  test('PANNE : arrêts suivants upcoming avec eta null', () {
    final res = EtaCalculator.compute(
      stops,
      reportAtCentreVille(status: Report.statusPanne),
      now: at0810,
    );
    expect(res[0].state, StopState.passed);
    expect(res[1].state, StopState.current);
    for (final e in res.skip(2)) {
      expect(e.state, StopState.upcoming);
      expect(e.eta, isNull);
    }
  });

  test('last null : tout unknown', () {
    final res = EtaCalculator.compute(stops, null, now: at0810);
    expect(res, hasLength(5));
    expect(res.every((e) => e.state == StopState.unknown && e.eta == null), isTrue);
  });
}
