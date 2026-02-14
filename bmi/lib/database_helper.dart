import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._instance();
  static Database? _database;

  DatabaseHelper._instance();

  Future<Database> get db async {
    _database ??= await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'appDBmi2.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _oncreateDb,
      onUpgrade: _onupgradeDb,
    );
  }

  Future _oncreateDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tbUsers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        email TEXT,
        pwd TEXT,
        weight REAL,
        height REAL,
        bmi REAL,
        bmi_Type TEXT,
        normal_weight REAL
      )
    ''');
  }

  Future _onupgradeDb(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE tbUsers ADD COLUMN normal_weight REAL');
    }
  }

  Future<int> insertUser(User user) async {
    Database db = await instance.db;
    return await db.insert('tbUsers', user.toMap());
  }

  Future<List<User>> getUsers() async {
    Database db = await instance.db;
    final maps = await db.query('tbUsers');
    return maps.map((e) => User.fromMap(e)).toList();
  }

  Future<int> updateUser(User user) async {
    Database db = await instance.db;
    return await db.update(
      'tbUsers',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    Database db = await instance.db;
    return await db.delete('tbUsers', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllUsers() async {
    Database db = await instance.db;
    await db.delete('tbUsers');
  }
}
