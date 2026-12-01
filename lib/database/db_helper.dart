import 'package:flutter_application_1/models/transction_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static Database? _database;
  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await initDatabase();
    return _database!;
  }

  static Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), "expense_tracker.db");
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
CREATE TABLE transactions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT,
  amount REAL,
  type TEXT,
  category TEXT,
  date TEXT,
  showHome INTEGER
)''');

    await db.execute('''
CREATE TABLE summary(
  id INTEGER PRIMARY KEY,
  totalIncome REAL,
  totalExpense REAL,
  balance REAL
)
''');

    await db.insert("summary", {
      "id": 1,
      "totalIncome": 0,
      "totalExpense": 0,
      "balance": 0,
    });
  }

  /// Summary Data Read
  static Future<Map<String, dynamic>> getSummary() async {
    final db = await database;

    final result = await db.query("summary", where: "id = ?", whereArgs: [1]);

    return result.first;
  }

  /// Summary Update
  static Future<void> updateSummary({
    required double totalIncome,
    required double totalExpense,
    required double balance,
  }) async {
    final db = await database;

    await db.update(
      "summary",
      {
        "totalIncome": totalIncome,
        "totalExpense": totalExpense,
        "balance": balance,
      },
      where: "id = ?",
      whereArgs: [1],
    );
  }

  /// Reset Summary
  static Future<void> resetSummary() async {
    final db = await database;

    await db.update(
      "summary",
      {"totalIncome": 0, "totalExpense": 0, "balance": 0},
      where: "id = ?",
      whereArgs: [1],
    );
  }

  ///////////////////////////////////////////////////////////////////////////////////////////////

  /// Insert Transaction
  static Future<int> insertTransaction(TransctionModel transaction) async {
    final db = await database;
    return await db.insert("transactions", transaction.toMap());
  }

  /// Get All Transactions
  static Future<List<TransctionModel>> getTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      "transactions",
      orderBy: "id DESC",
    );
    return List.generate(
      maps.length,
      (index) => TransctionModel.fromMap(maps[index]),
    );
  }

  /// Home Screen Only Data
  static Future<List<TransctionModel>> getHomeTransactions() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      "transactions",
      where: "showHome = ?",
      whereArgs: [1],
      orderBy: "id DESC",
    );

    return List.generate(
      maps.length,
      (index) => TransctionModel.fromMap(maps[index]),
    );
  }

  /// Hide From Home
  static Future<void> hideFromHome(int id) async {
    final db = await database;

    await db.update(
      "transactions",
      {"showHome": 0},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  /// Delete Transaction
  static Future<int> deleteTransaction(int id) async {
    final db = await database;

    return await db.delete("transactions", where: "id = ?", whereArgs: [id]);
  }

  /// Update Transaction
  static Future<int> updateTransaction(TransctionModel transaction) async {
    final db = await database;

    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }
}
