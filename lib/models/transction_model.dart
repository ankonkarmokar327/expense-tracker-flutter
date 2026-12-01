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

  factory TransctionModel.fromMap(Map<String, dynamic> map) {
    return TransctionModel(
      id: map["id"],
      title: map["title"],

      amount: map["amount"],

      type: map["type"],

      category: map["category"],

      date: map["date"],

      showHome: map["showHome"],
    );
  }
}
