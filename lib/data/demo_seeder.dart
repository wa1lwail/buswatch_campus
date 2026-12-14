import 'package:sqflite/sqflite.dart';

/// Données de démonstration : 4 lignes de bus à Nador avec leurs arrêts.
/// Aucun signalement n'est inséré (ils viennent des utilisateurs).
class DemoSeeder {
  DemoSeeder._();

  /// (code, nom, couleur, [(arrêt, minutes depuis l'arrêt précédent)])
  static const List<(String, String, String, List<(String, int)>)> _lines = [
    ('L1', 'Gare → Faculté', '#1E3A8A', [
      ('Gare Routière', 0),
      ('Centre-Ville', 5),
      ('Bibliothèque', 6),
      ('Cité Universitaire', 8),
      ('Faculté', 4),
    ]),
    ('L2', 'Cité U → EST Nador', '#0D9488', [
      ('Cité Universitaire', 0),
      ('Hay Al Matar', 4),
      ('Rond-point Laari Cheikh', 6),
      ('Boulevard Hassan II', 5),
      ('Hay Ouled Mimoun', 7),
      ('EST Nador', 3),
    ]),
    ('L3', 'Corniche → Campus', '#7C3AED', [
      ('Corniche Marchica', 0),
      ('Place Al Massira', 4),
      ('Marché Central', 3),
      ('Hay Kindy', 6),
      ('Hôpital Al Hassani', 5),
      ('Hay Al Amal', 8),
      ('Campus Selouane', 9),
    ]),
    ('L4', 'Selouane → Centre-Ville', '#DB2777', [
      ('Selouane Centre', 0),
      ('Route de Selouane', 9),
      ('Hay Al Matar', 7),
      ('Marché Central', 5),
      ('Centre-Ville', 3),
    ]),
  ];

  /// Insère les lignes et leurs arrêts dans une seule transaction :
  /// soit tout est inséré, soit rien.
  static Future<void> seed(Database db) async {
    await db.transaction((txn) async {
      for (final (code, name, color, stops) in _lines) {
        final lineId = await txn.insert('bus_lines', {
          'code': code,
          'name': name,
          'color_hex': color,
        });
        for (var i = 0; i < stops.length; i++) {
          final (stopName, mins) = stops[i];
          await txn.insert('bus_stops', {
            'line_id': lineId,
            'name': stopName,
            'stop_order': i + 1,
            'mins_from_prev': mins,
          });
        }
      }
    });
  }
}
