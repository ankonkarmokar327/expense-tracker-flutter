import 'package:shared_preferences/shared_preferences.dart';

import '../database/db_helper.dart';
import '../models/transction_model.dart';

class TransactionService {
  // Reset Balance dile ei id porjonto shob transaction summary theke baad jabe
  static const String _baselineKey = "summaryBaselineId";

  // add / update / delete er por summary nijei update hoy,
  // tai kono screen e recalculate dak-te bhule gele-o balance bhul hobe na

  Future<int> addTransaction(TransctionModel transaction) async {
    final id = await DbHelper.insertTransaction(transaction);
    await recalculateSummary();
    return id;
  }

  Future<List<TransctionModel>> getTransactions() async {
    return await DbHelper.getTransactions();
  }

  Future<List<TransctionModel>> getHomeTransactions() async {
    return await DbHelper.getHomeTransactions();
  }

  // Shudhu Home theke lukay, History / Notification e thake
  Future<void> hideFromHome(int id) async {
    await DbHelper.hideFromHome(id);
  }

  Future<Map<String, dynamic>> getSummary() async {
    return await DbHelper.getSummary();
  }

  Future<void> resetSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final maxId = await DbHelper.getMaxTransactionId();

    // Transaction gula History te thakbe, kintu notun hisab 0 theke shuru hobe
    await prefs.setInt(_baselineKey, maxId);
    await DbHelper.resetSummary();
  }

  // Permanent delete (History theke)
  Future<int> deleteTransaction(int id) async {
    final rows = await DbHelper.deleteTransaction(id);
    await recalculateSummary();
    return rows;
  }

  Future<int> updateTransaction(TransctionModel transaction) async {
    final rows = await DbHelper.updateTransaction(transaction);
    await recalculateSummary();
    return rows;
  }

  Future<void> recalculateSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final baseline = prefs.getInt(_baselineKey) ?? 0;

    final totals = await DbHelper.getTotals(afterId: baseline);

    final double income = totals["income"] ?? 0.0;
    final double expense = totals["expense"] ?? 0.0;

    await DbHelper.updateSummary(
      totalIncome: income,
      totalExpense: expense,
      balance: income - expense,
    );
  }
}
