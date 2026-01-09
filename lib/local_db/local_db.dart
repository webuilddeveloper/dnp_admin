import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDB {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'home.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
         CREATE TABLE history (
          booking_id TEXT PRIMARY KEY,
          visitor_name TEXT,
          park_name TEXT,
          entrance TEXT,
          ticket_type TEXT,
          checkin_time TEXT,
          total_visitors INTEGER,
          vehicles TEXT,
          status TEXT
        )

        ''');
        await db.execute('''
        CREATE TABLE banners (
        id TEXT PRIMARY KEY,
        image_url TEXT,
        link_url TEXT
      )
        ''');

        await db.execute('''
        CREATE TABLE Officer(
          officer_id TEXT PRIMARY KEY,
          full_name TEXT,
          position TEXT,
          park_name TEXT,
          entrance_name TEXT,
          image_url TEXT
)
      ''');
      },
    );
  }
}
