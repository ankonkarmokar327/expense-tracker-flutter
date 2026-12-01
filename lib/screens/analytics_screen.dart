import 'package:flutter/material.dart';

import '../models/transction_model.dart';
import '../services/transaction_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => AnalyticsScreenState();
}

class AnalyticsScreenState extends State<AnalyticsScreen> {
  final TransactionService service = TransactionService();

  List<TransctionModel> transactions = [];

  double food = 0;
  double transport = 0;
  double shopping = 0;
  double health = 0;
  double salary = 0;
  double others = 0;

  double totalExpense = 0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    transactions = await service.getTransactions();

    food = 0;
    transport = 0;
    shopping = 0;
    health = 0;
    salary = 0;
    others = 0;
    totalExpense = 0;

    for (var transaction in transactions) {
      // Income + Salary hole shudhu salary card e jog hobe
      if (transaction.type == "Income") {
        if (transaction.category == "Salary") {
          salary += transaction.amount;
        }
        continue;
      }

      totalExpense += transaction.amount;

      switch (transaction.category) {
        case "Food":
          food += transaction.amount;
          break;
        case "Transport":
          transport += transaction.amount;
          break;
        case "Shopping":
          shopping += transaction.amount;
          break;
        case "Health":
          health += transaction.amount;
          break;
        case "Salary":
          salary += transaction.amount;
          break;
        default:
          others += transaction.amount;
      }
    }

    if (!mounted) return;
    setState(() {});
  }

  double getPercent(double amount) {
    if (totalExpense == 0) return 0;
    return (amount / totalExpense) * 100;
  }

  // minimum 85, maximum 140
  double getBubbleSize(double amount) {
    final percent = getPercent(amount);
    return (85 + percent * 0.6).clamp(85, 140).toDouble();
  }

  Widget categoryBubble({
    required String title,
    required double amount,
    required Color color,
  }) {
    final size = getBubbleSize(amount);
    final hasData = amount > 0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(hasData ? .35 : .15),
            color.withOpacity(hasData ? .95 : .45),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "${getPercent(amount).toStringAsFixed(1)}%",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "৳${amount.toStringAsFixed(0)}",
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTile(
    String title,
    double amount,
    Color color,
    IconData icon, {
    bool showPercent = true,
  }) {
    final percent = getPercent(amount);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(.15),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "৳ ${amount.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (showPercent)
                    Text(
                      "${percent.toStringAsFixed(1)}%",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ],
          ),
          if (showPercent) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 7,
                backgroundColor: color.withOpacity(.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Boro amount age dekhabe
    final bubbles = [
      {"title": "Food", "amount": food, "color": Colors.orange},
      {"title": "Transport", "amount": transport, "color": Colors.blue},
      {"title": "Shopping", "amount": shopping, "color": Colors.purple},
      {"title": "Health", "amount": health, "color": Colors.green},
      {"title": "Others", "amount": others, "color": Colors.red},
    ];
    bubbles.sort(
      (a, b) => (b["amount"] as double).compareTo(a["amount"] as double),
    );

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: SingleChildScrollView(
        // Niche nav bar er jonno extra jaygay
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          children: [
            // ===== Header =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.red.shade900, Colors.deepOrange],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const Text(
                      "Analytics",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Total Expense",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "৳ ${totalExpense.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 25),
                    Wrap(
                      alignment: WrapAlignment.center,
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: bubbles.map((b) {
                        return categoryBubble(
                          title: b["title"] as String,
                          amount: b["amount"] as double,
                          color: b["color"] as Color,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // ===== Category list =====
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Categories",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  buildTile("Food", food, Colors.orange, Icons.fastfood),
                  buildTile(
                    "Transport",
                    transport,
                    Colors.blue,
                    Icons.directions_bus,
                  ),
                  buildTile(
                    "Shopping",
                    shopping,
                    Colors.purple,
                    Icons.shopping_bag,
                  ),
                  buildTile(
                    "Health",
                    health,
                    Colors.green,
                    Icons.favorite,
                  ),
                  buildTile(
                    "Others",
                    others,
                    Colors.red,
                    Icons.more_horiz,
                  ),
                  buildTile(
                    "Salary",
                    salary,
                    Colors.teal,
                    Icons.account_balance_wallet,
                    showPercent: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}