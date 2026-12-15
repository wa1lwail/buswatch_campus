import '../data/bus_repository.dart';

class AntiSpamService {
  AntiSpamService(this._repository);

  final BusRepository _repository;

  static const Duration waitDuration = Duration(minutes: 2);

  Future<Duration?> remainingWait(int lineId) async {
    final lastReportTime =
    await _repository.getLastReportTime(lineId);

    if (lastReportTime == null) {
      return null;
    }

    final elapsed = DateTime.now().difference(lastReportTime);

    if (elapsed >= waitDuration) {
      return null;
    }

    return waitDuration - elapsed;
  }
}
