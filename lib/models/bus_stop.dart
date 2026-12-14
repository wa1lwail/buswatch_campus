/// Un arrêt d'une ligne (table `bus_stops`).
class BusStop {
  final int? id;
  final int lineId;
  final String name;

  /// Position de l'arrêt sur la ligne (1 = premier arrêt).
  final int stopOrder;

  /// Durée en minutes depuis l'arrêt précédent (0 pour le premier).
  final int minsFromPrev;

  const BusStop({
    this.id,
    required this.lineId,
    required this.name,
    required this.stopOrder,
    required this.minsFromPrev,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'line_id': lineId,
        'name': name,
        'stop_order': stopOrder,
        'mins_from_prev': minsFromPrev,
      };

  factory BusStop.fromMap(Map<String, Object?> map) => BusStop(
        id: map['id'] as int?,
        lineId: map['line_id'] as int,
        name: map['name'] as String,
        stopOrder: map['stop_order'] as int,
        minsFromPrev: map['mins_from_prev'] as int,
      );

  @override
  String toString() => 'BusStop($id, $name, #$stopOrder)';
}
