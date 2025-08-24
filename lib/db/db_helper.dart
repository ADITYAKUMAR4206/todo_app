import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo_model.dart';
import '../models/user_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'todo.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            isDone INTEGER,
            dueDate TEXT,
            userId INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE,
            password TEXT,
            name TEXT,
            profilePic TEXT,
            isLoggedIn INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE todos ADD COLUMN dueDate TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE todos ADD COLUMN userId INTEGER');
        }
      },
    );
  }

  // ===================== User Methods =====================
  Future<List<Map<String, Object?>>> getAllUsers() async {
    final db = await database;
    return await db.query("users");
  }

  static Future<void> switchUser(int newUserId) async {
    final db = await DBHelper().database;
    // Reset all users
    await db.update('users', {'isLoggedIn': 0});
    // Set new user as logged in
    await db.update('users', {'isLoggedIn': 1}, where: 'id = ?', whereArgs: [newUserId]);
  }

  static Future<int> addUser(String email, String password, String name) async {
    final db = await DBHelper().database;
    return await db.insert(
      "users",
      {
        "email": email,
        "password": password,
        "name": name,
        "isLoggedIn": 0
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<int> deleteUser(String email) async {
    final db = await database;
    print("deleted user is $email");
    return await db.delete('users', where: 'email = ?', whereArgs: [email]);

  }

  static Future<User?> loginUser(String email, String password) async {
    final db = await DBHelper().database;
    final res = await db.query(
      "users",
      where: "email=? AND password=?",
      whereArgs: [email, password],
    );

    if (res.isNotEmpty) {
      // await db.update("users", {"isLoggedIn": 0});
      await db.update(
        "users",
        {"isLoggedIn": 1},
        where: "email=? AND password=?",
        whereArgs: [email, password],
      );
      return User.fromMap(res.first);
    }
    return null;
  }

  static Future<User?> getLoggedInUser() async {
    final db = await DBHelper().database;
    final res = await db.query("users", where: "isLoggedIn = ?", whereArgs: [1]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  static Future<int> logoutUser() async {
    final db = await DBHelper().database;
    return await db.update("users", {"isLoggedIn": 0}, where: "isLoggedIn = ?", whereArgs: [1]);
  }

  static Future<int> updatePassword(String email, String newPass) async {
    final db = await DBHelper().database;
    return await db.update("users", {"password": newPass}, where: "email=?", whereArgs: [email]);
  }

  // ===================== Todo Methods =====================
  Future<int> insertTodo(Todo todo, int userId) async {
    final db = await database;
    todo.userId = userId;
    return await db.insert('todos', todo.toMap());
  }

  Future<List<Todo>> getTodos(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
    await db.query('todos', where: 'userId = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
