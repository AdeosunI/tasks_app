import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = "tasks.db";
  static const _databaseVersion = 1;
  static const _table = 'tasks';
  static const _primaryKey = 'id';
  late Database _db;

  Future<void> init() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    _db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
CREATE TABLE $_table (
$_primaryKey INTEGER PRIMARY KEY,
name TEXT NOT NULL,
is_complete INTEGER NOT NULL DEFAULT 0
)
''');
  }

  Future<int> insert(Map<String, dynamic> task) async {
    return await _db.insert(_table, task);
  }

  Future<List<Map<String, dynamic>>> queryAllRows() async {
    return await _db.query(_table);
  }

  Future<int> updateIsComplete(int id, bool isComplete) async {
    return await _db.update(
      _table,
      {'is_complete': isComplete ? 1 : 0},
      where: '$_primaryKey = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    return await _db.delete(_table, where: '$_primaryKey = ?', whereArgs: [id]);
  }
}
