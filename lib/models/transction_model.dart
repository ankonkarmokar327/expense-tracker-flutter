import 'package:flutter/foundation.dart';

class TransctionModel {
  int? id;
  String title;
  double amount;
  String type;
  String category;
  String date;
  int showHome;

  TransctionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.showHome,
  });

  /// date string kharap hole app crash korbe na, ekhonkar somoy dibe
  DateTime get parsedDate => DateTime.tryParse(date) ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "amount": amount,
      "type": type,
      "category": category,
      "date": date,
      "showHome": showHome,
    };
  }

  // DB te kono value null/int ashleo crash korbe na
  factory TransctionModel.fromMap(Map<String, dynamic> map) {
    return TransctionModel(
      id: map["id"] as int?,
      title: (map["title"] ?? "") as String,
      amount: ((map["amount"] ?? 0) as num).toDouble(),
      type: (map["type"] ?? "Expense") as String,
      category: (map["category"] ?? "Others") as String,
      date: (map["date"] ?? DateTime.now().toString()) as String,
      showHome: (map["showHome"] ?? 1) as int,
    );
  }
}
