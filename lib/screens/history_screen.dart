import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transction_model.dart';
import '../services/transaction_service.dart';
import '../widgets/custom_bottom_nav.dart';
import 'add_transaction_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final TransactionService service = TransactionService();

  List<TransctionModel> transactions = [];

  String selectedFilter = "All";

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final data = await service.getTransactions();

    // Screen bondho hoye gele setState korle error ashto
    if (!mounted) return;

    setState(() {
      transactions = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<TransctionModel> filteredTransactions = transactions;

    if (selectedFilter == "Today") {
      String today = DateTime.now().toString().substring(0, 10);

      filteredTransactions = transactions.where((transaction) {
        return transaction.date.startsWith(today);
      }).toList();
    }

    if (selectedFilter == "This Month") {
      String currentMonth = DateTime.now().toString().substring(0, 7);

      filteredTransactions = transactions.where((transaction) {
        return transaction.date.startsWith(currentMonth);
      }).toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "Transaction History",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const SizedBox(width: 15),

                ChoiceChip(
                  label: const Text("All"),
                  selected: selectedFilter == "All",
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = "All";
                    });
                  },
                ),

                const SizedBox(width: 10),

                ChoiceChip(
                  label: const Text("Today"),
                  selected: selectedFilter == "Today",
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = "Today";
                    });
                  },
                ),

                const SizedBox(width: 10),

                ChoiceChip(
                  label: const Text("This Month"),
                  selected: selectedFilter == "This Month",
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = "This Month";
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(child: Text("No Transaction Found"))
                : ListView.builder(
                    padding: const EdgeInsets.all(15),

                    itemCount: filteredTransactions.length,

                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];

                      return Dismissible(
                        key: Key(transaction.id.toString()),

                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),

                        // History theke delete = permanent delete
                        // (Home, Notification, Analytics shob jaygaya theke jabe)
                        onDismissed: (_) async {
                          final id = transaction.id!;

                          // Dismissible niyom: age list theke shoriye dite hobe,
                          // na hole "dismissed Dismissible is still part of the tree" error
                          setState(() {
                            transactions.removeWhere((t) => t.id == id);
                          });

                          try {
                            await service.deleteTransaction(id);
                          } catch (_) {
                            await loadTransactions();
                          }
                        },

                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),

                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),

                          child: ListTile(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTransactionScreen(
                                    transaction: transaction,
                                  ),
                                ),
                              );

                              if (result == true) {
                                await loadTransactions();
                              }

                              if (mounted) {
                                setState(() {});
                              }
                            },
                            leading: CircleAvatar(
                              backgroundColor: transaction.type == "Income"
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              child: Icon(
                                transaction.type == "Income"
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: transaction.type == "Income"
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),

                            title: Text(
                              transaction.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(transaction.category),

                                Text(
                                  DateFormat(
                                    "dd MMM yyyy • hh:mm a",
                                  ).format(transaction.parsedDate),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),

                            trailing: Text(
                              "৳ ${transaction.amount.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: transaction.type == "Income"
                                    ? Colors.green
                                    : Colors.red,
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
