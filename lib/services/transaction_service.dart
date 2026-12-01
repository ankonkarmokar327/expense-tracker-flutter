import '../database/db_helper.dart';
import '../models/transction_model.dart';

class TransactionService {
  Future<int> addTransaction(TransctionModel transaction) async {
    return await DbHelper.insertTransaction(transaction);
  }

  Future<List<TransctionModel>> getTransactions() async {
    return await DbHelper.getTransactions();
  }

  Future<List<TransctionModel>> getHomeTransactions() async {
    return await DbHelper.getHomeTransactions();
  }

  Future<void> hideFromHome(int id) async {
    await DbHelper.hideFromHome(id);
  }

  Future<Map<String, dynamic>> getSummary() async {
    return await DbHelper.getSummary();
  }

  Future<void> resetSummary() async {
    await DbHelper.resetSummary();
  }

  Future<int> deleteTransaction(int id) async {
    return await DbHelper.deleteTransaction(id);
  }

  Future<int> updateTransaction(TransctionModel transaction) async {
    return await DbHelper.updateTransaction(transaction);
  }

  Future<void> recalculateSummary() async {
    final transactions = await DbHelper.getTransactions();

    double income = 0;
    double expense = 0;

    for (var transaction in transactions) {
      if (transaction.type == "Income") {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }
    }

    await DbHelper.updateSummary(
      totalIncome: income,
      totalExpense: expense,
      balance: income - expense,
    );
  }
}
