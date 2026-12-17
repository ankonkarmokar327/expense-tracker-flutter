import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transction_model.dart';
import '../services/transaction_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final TransactionService service = TransactionService();

  List<TransctionModel> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  List<String> hiddenIds = [];

  Future<void> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    hiddenIds = prefs.getStringList("hiddenNotifications") ?? [];

    final all = await service.getTransactions();

    if (!mounted) return;

    setState(() {
      transactions = all
          .where((t) => !hiddenIds.contains(t.id.toString()))
          .take(20)
          .toList();
      isLoading = false;
    });
  }

  Future<void> hideNotification(int id) async {
    final prefs = await SharedPreferences.getInstance();
    if (!hiddenIds.contains(id.toString())) {
      hiddenIds.add(id.toString());
    }
    await prefs.setStringList("hiddenNotifications", hiddenIds);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final all = await service.getTransactions();

    // Shob transaction er id hide list e rakho
    hiddenIds = all.map((t) => t.id.toString()).toList();
    await prefs.setStringList("hiddenNotifications", hiddenIds);

    if (!mounted) return;

    setState(() {
      transactions = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Column(
        children: [
          // ===== Header =====
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 10, 20, 25),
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
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      "Notifications",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Title ke thik majhkhane rakhar jonno
                  transactions.isEmpty
                      ? const SizedBox(width: 48)
                      : TextButton(
                          onPressed: clearAll,
                          child: const Text(
                            "Clear",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                ],
              ),
            ),
          ),

          // ===== List =====
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 70,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "No Notifications Yet",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final t = transactions[index];
                      final isIncome = t.type == "Income";
                      final color = isIncome ? Colors.green : Colors.red;
                      return Dismissible(
                        key: Key(t.id.toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        // Notification theke delete = shudhu Notification theke lukano
                        // (Home / History te transaction thakbe)
                        onDismissed: (_) async {
                          final id = t.id!;
                          setState(() {
                            transactions.removeWhere((x) => x.id == id);
                          });
                          await hideNotification(id);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: color.withValues(alpha: .12),
                              child: Icon(
                                isIncome
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: color,
                              ),
                            ),
                            title: Text(
                              isIncome
                                  ? "Income added: ${t.title}"
                                  : "Expense added: ${t.title}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "${t.category} • ${DateFormat("dd MMM yyyy • hh:mm a").format(t.parsedDate)}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            trailing: Text(
                              "৳ ${t.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
