/// Un signalement d'un étudiant (table `reports`).
///
/// [lineCode] et [stopName] ne sont pas stockés : ils sont remplis par JOIN
/// dans le repository, et [toMap] ne les inclut pas.
class Report {
  static const statusPassage = 'PASSAGE';
  static const statusComplet = 'COMPLET';
  static const statusRetard = 'RETARD';
  static const statusPanne = 'PANNE';
  static const statuses = [statusPassage, statusComplet, statusRetard, statusPanne];

  final int? id;
  final int lineId;
  final int stopId;

  /// PASSAGE, COMPLET, RETARD ou PANNE.
  final String status;

  /// Niveau d'affluence : 1 (vide) .. 3 (plein).
  final int crowdLevel;
  final DateTime createdAt;

  final String? lineCode;
  final String? stopName;

  Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
    this.lineCode,
    this.stopName,
  })  : assert(statuses.contains(status), 'status invalide: $status'),
        assert(crowdLevel >= 1 && crowdLevel <= 3, 'crowdLevel hors 1..3');

  Map<String, Object?> toMap() => {
        'id': id,
        'line_id': lineId,
        'stop_id': stopId,
        'status': status,
        'crowd_level': crowdLevel,
        'created_at': createdAt.toIso8601String(),
      };

  factory Report.fromMap(Map<String, Object?> map) => Report(
        id: map['id'] as int?,
        lineId: map['line_id'] as int,
        stopId: map['stop_id'] as int,
        status: map['status'] as String,
        crowdLevel: map['crowd_level'] as int,
        createdAt: DateTime.parse(map['created_at'] as String),
        lineCode: map['line_code'] as String?,
        stopName: map['stop_name'] as String?,
      );

  @override
  String toString() => 'Report($id, line=$lineId, stop=$stopId, $status, $createdAt)';
}
