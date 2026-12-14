import 'package:sqflite/sqflite.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

/// Point d'accès unique aux données pour les écrans (P2/P3).
///
/// Toutes les requêtes sont paramétrées (`?` + whereArgs/arguments) :
/// aucune valeur saisie n'est concaténée dans le SQL.
class BusRepository {
  BusRepository({Future<Database> Function()? databaseProvider})
      : _dbProvider = databaseProvider ?? (() => DbHelper.instance.database);

  final Future<Database> Function() _dbProvider;

  /// SELECT commun : un report + code de la ligne + nom de l'arrêt.
  static const _reportSelect = '''
    SELECT r.id, r.line_id, r.stop_id, r.status, r.crowd_level, r.created_at,
           l.code AS line_code, s.name AS stop_name
    FROM reports r
    JOIN bus_lines l ON l.id = r.line_id
    JOIN bus_stops s ON s.id = r.stop_id
  ''';

  Future<List<BusLine>> getLines() async {
    final db = await _dbProvider();
    final rows = await db.query('bus_lines', orderBy: 'code');
    return rows.map(BusLine.fromMap).toList();
  }

  /// Cherche dans le code, le nom de la ligne ou le nom d'un de ses arrêts.
  /// Insensible à la casse, sans doublons.
  Future<List<BusLine>> searchLines(String q) async {
    final query = q.trim();
    if (query.isEmpty) return getLines();

    // On échappe les jokers LIKE (% et _) tapés par l'utilisateur.
    final escaped = query
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final pattern = '%${escaped.toLowerCase()}%';

    final db = await _dbProvider();
    final rows = await db.rawQuery('''
      SELECT DISTINCT l.id, l.code, l.name, l.color_hex
      FROM bus_lines l
      LEFT JOIN bus_stops s ON s.line_id = l.id
      WHERE LOWER(l.code) LIKE ? ESCAPE '\\'
         OR LOWER(l.name) LIKE ? ESCAPE '\\'
         OR LOWER(s.name) LIKE ? ESCAPE '\\'
      ORDER BY l.code
    ''', [pattern, pattern, pattern]);
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getStops(int lineId) async {
    final db = await _dbProvider();
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  /// Dernier signalement de la ligne (avec lineCode et stopName), ou null.
  Future<Report?> getLatestReport(int lineId) async {
    final db = await _dbProvider();
    final rows = await db.rawQuery('''
      $_reportSelect
      WHERE r.line_id = ?
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT 1
    ''', [lineId]);
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  Future<List<Report>> getRecentReports({int limit = 10}) async {
    final db = await _dbProvider();
    final rows = await db.rawQuery('''
      $_reportSelect
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT ?
    ''', [limit]);
    return rows.map(Report.fromMap).toList();
  }

  /// Insère un signalement et renvoie son id.
  Future<int> insertReport(Report r) async {
    final db = await _dbProvider();
    final map = r.toMap()..remove('id'); // id généré par AUTOINCREMENT
    return db.insert('reports', map);
  }

  /// Date du dernier signalement sur la ligne (utile pour l'anti-spam).
  Future<DateTime?> getLastReportTime(int lineId) async {
    final db = await _dbProvider();
    final rows = await db.query(
      'reports',
      columns: ['created_at'],
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DateTime.parse(rows.first['created_at'] as String);
  }
}
