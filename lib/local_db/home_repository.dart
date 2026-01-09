import 'package:sqflite/sqflite.dart';
import 'local_db.dart';

class HomeRepository {
  // ############################### Banners ####################################
  Future<void> saveBanners(List<Map<String, dynamic>> list) async {
    final db = await LocalDB.db;
    final batch = db.batch();
    for (var item in list) {
      batch.insert(
        'banners',
        item,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getBanners() async {
    final db = await LocalDB.db;
    final result = await db.query('banners');
    print('########### Get Banners from Local DB ###########');
    print(result);
    return result;
  }

  // ############################### History ####################################

  Future<void> saveHistory(List<Map<String, dynamic>> list) async {
    final db = await LocalDB.db;
    final batch = db.batch();
    for (var item in list) {
      batch.insert(
        'history',
        item,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await LocalDB.db;
    final result = await db.query('history', orderBy: 'checkin_time DESC');
    print('########### Get History from Local DB ###########');
    print(result);

    return db.query('history', orderBy: 'checkin_time DESC');
  }

  // ############################### Officer ####################################
  Future<void> saveOfficer(Map<String, dynamic> Officer) async {
    final db = await LocalDB.db;

    await db.insert(
      'Officer',
      Officer,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, Object?>>> getOfficer() async {
    final db = await LocalDB.db;
    final result = await db.query('Officer');
    final path = await getDatabasesPath();
    print(' ############ Database Path ###########');
    print(path);
    return result;
  }
}
