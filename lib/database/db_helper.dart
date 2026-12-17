import 'package:flutter_application_1/models/transction_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  // Database ekbar-i khola hobe. 4ta screen ek shathe load holeo ekta-i connection hobe
  static Future<Database>? _dbFuture;

  static Future<Database> get database {
    return _dbFuture ??= _openOnce();
  }

  static Future<Database> _openOnce() async {
    try {
      return await initDatabase();
    } catch (_) {
      // fail korle porer bar abar chesta korte parbe
      _dbFuture = null;
      rethrow;
    }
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

    // Row na thakle crash na kore notun row baniye dey
    if (result.isEmpty) {
      final Map<String, dynamic> fresh = {
        "id": 1,
        "totalIncome": 0.0,
        "totalExpense": 0.0,
        "balance": 0.0,
      };
      await db.insert(
        "summary",
        fresh,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return fresh;
    }

    return result.first;
  }

  /// Summary Update
  static Future<void> updateSummary({
    required double totalIncome,
    required double totalExpense,
    required double balance,
  }) async {
    final db = await database;

    await db.insert("summary", {
      "id": 1,
      "totalIncome": totalIncome,
      "totalExpense": totalExpense,
      "balance": balance,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Reset Summary
  static Future<void> resetSummary() async {
    await updateSummary(totalIncome: 0, totalExpense: 0, balance: 0);
  }

  /// afterId er pore thaka transaction gulor Income / Expense er jog
  static Future<Map<String, double>> getTotals({int afterId = 0}) async {
    final db = await database;

    final rows = await db.rawQuery(
      "SELECT type, SUM(amount) AS total FROM transactions "
      "WHERE id > ? GROUP BY type",
      [afterId],
    );

    double income = 0.0;
    double expense = 0.0;

    for (final row in rows) {
      final total = ((row["total"] ?? 0) as num).toDouble();
      if (row["type"] == "Income") {
        income += total;
      } else {
        expense += total;
      }
    }

    return {"income": income, "expense": expense};
  }

  /// Shobcheye boro transaction id (reset er somoy lagbe)
  static Future<int> getMaxTransactionId() async {
    final db = await database;
    final rows = await db.rawQuery("SELECT MAX(id) AS maxId FROM transactions");
    if (rows.isEmpty) return 0;
    return (rows.first["maxId"] as int?) ?? 0;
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

  /// Home Screen Only Data (limit: transaction onek holeo Home slow hobe na)
  static Future<List<TransctionModel>> getHomeTransactions({
    int limit = 50,
  }) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      "transactions",
      where: "showHome = ?",
      whereArgs: [1],
      orderBy: "id DESC",
      limit: limit,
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
