import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'djneo.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY,
          username TEXT,
          password TEXT
        )
      ''');
        // Usuario por defecto para pruebas
        await db.rawInsert(
          "INSERT INTO users (username, password) VALUES ('neo', 'admin123')",
        );
      },
    );
  }

  Future<bool> login(String username, String password) async {
    final dbClient = await db;
    var res = await dbClient.rawQuery(
      "SELECT * FROM users WHERE username = '$username' AND password = '$password'",
    );
    return res.isNotEmpty;
  }
}
