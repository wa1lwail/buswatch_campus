import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_seeder.dart';

/// Accès unique (singleton) à la base SQLite locale `buswatch.db`.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _dbName = 'buswatch.db';
  static const _dbVersion = 1;

  Database? _db;

  /// Ouvre la base au premier appel, puis renvoie toujours la même instance.
  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onOpen: _onOpen,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // SQLite n'applique les clés étrangères que si on l'active explicitement.
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        code      TEXT NOT NULL UNIQUE,
        name      TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE bus_stops (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id        INTEGER NOT NULL,
        name           TEXT NOT NULL,
        stop_order     INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE reports (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id     INTEGER NOT NULL,
        stop_id     INTEGER NOT NULL,
        status      TEXT NOT NULL
                    CHECK (status IN ('PASSAGE', 'COMPLET', 'RETARD', 'PANNE')),
        crowd_level INTEGER NOT NULL CHECK (crowd_level BETWEEN 1 AND 3),
        created_at  TEXT NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id),
        FOREIGN KEY (stop_id) REFERENCES bus_stops(id)
      )
    ''');
  }

  /// Remplit les données de démo si la table bus_lines est vide.
  Future<void> _onOpen(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM bus_lines'),
        ) ??
        0;
    if (count == 0) {
      await DemoSeeder.seed(db);
    }
  }
}
