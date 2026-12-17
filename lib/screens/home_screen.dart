import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/add_transaction_screen.dart';
import 'package:intl/intl.dart';

import '../models/transction_model.dart';
import '../services/transaction_service.dart';
import '../widgets/custom_bottom_nav.dart';
import '../database/db_helper.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final TransactionService service = TransactionService();

  List<TransctionModel> transactions = [];

  double totalIncome = 0;
  double totalExpense = 0;
  double balance = 0;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final data = await service.getHomeTransactions();

    Map<String, dynamic> summary = await DbHelper.getSummary();

    // Screen bondho hoye gele setState korle error ashto
    if (!mounted) return;

    setState(() {
      transactions = data;

      totalIncome = (summary["totalIncome"] ?? 0).toDouble();

      totalExpense = (summary["totalExpense"] ?? 0).toDouble();

      balance = (summary["balance"] ?? 0).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(35),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.red.shade900, Colors.deepOrange],
                  ),
                ),

                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundImage: AssetImage("assets/profilep.jpg"),
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: const Icon(
                              Icons.notifications_none,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "Balance",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),

                    const SizedBox(height: 10),

                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white38,
                            Colors.white,
                            Colors.white,
                            Colors.white38,
                          ],
                          stops: [0.0, 0.25, 0.75, 1.0],
                        ).createShader(bounds);
                      },
                      child: Text(
                        "৳ ${balance.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "+0% this month",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      height: 150,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 25,
                            right: 25,
                            child: Container(
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.08),
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 10,
                            left: 15,
                            right: 15,
                            child: Container(
                              height: 95,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.12),
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 20,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 110,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.18),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: const [
                                      Text(
                                        "**** 9286",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                        ),
                                      ),

                                      Icon(
                                        Icons.credit_card,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: const [
                                      Text(
                                        "08/32",
                                        style: TextStyle(color: Colors.white70),
                                      ),

                                      Text(
                                        "VISA",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddTransactionScreen(),
                          ),
                        );
                        await loadTransactions();
                      },
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_outward),
                            SizedBox(width: 5),
                            Text(
                              "Income",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text("৳ ${totalIncome.toStringAsFixed(2)}"),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddTransactionScreen(),
                          ),
                        );
                        await loadTransactions();
                      },
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_downward),
                            SizedBox(width: 5),
                            Text(
                              "Expense",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text("৳ ${totalExpense.toStringAsFixed(2)}"),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "Recent Transactions",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  Text("View All", style: TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 20),
              const SizedBox(height: 20),

              transactions.isEmpty
                  ? const Center(
                      child: Text(
                        "No Transactions Yet",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = transactions[index];

                        return Dismissible(
                          key: Key(transaction.id.toString()),

                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.red,
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          // Home theke delete = shudhu Home theke lukano
                          // (History o Notification e transaction thakbe)
                          onDismissed: (direction) async {
                            final id = transaction.id!;

                            setState(() {
                              transactions.removeWhere((t) => t.id == id);
                            });

                            try {
                              await DbHelper.hideFromHome(id);
                            } catch (_) {
                              await loadTransactions();
                            }
                          },
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: ListTile(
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

                              title: Text(transaction.title),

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
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
