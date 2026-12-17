import 'package:flutter/material.dart';
import '../models/transction_model.dart';
import '../services/transaction_service.dart';
import '../database/db_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransctionModel? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final TransactionService service = TransactionService();

  // Double tap korle duibar save / duibar pop hoye app crash korto, ei flag seta thamay
  bool isSaving = false;

  Future<void> saveTransaction() async {
    if (isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      double amount = double.parse(amountController.text.trim());

      TransctionModel transaction = TransctionModel(
        id: widget.transaction?.id,
        title: titleController.text.trim(),
        amount: amount,
        type: selectedType,
        category: selectedCategory,
        date: widget.transaction?.date ?? DateTime.now().toString(),
        // Edit korle ager showHome-i thakbe (Home theke delete kora transaction
        // edit korle abar Home e phire ashbe na)
        showHome: widget.transaction?.showHome ?? 1,
      );

      // add / update er por summary service nijei recalculate kore
      if (widget.transaction == null) {
        await service.addTransaction(transaction);
      } else {
        await service.updateTransaction(transaction);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong. Please try again.")),
      );
    }
  }

  final _formKey = GlobalKey<FormState>();

  TextEditingController titleController = TextEditingController();

  TextEditingController amountController = TextEditingController();

  String selectedType = "Expense";

  String selectedCategory = "Food";

  // Dropdown e je value nei oi value dile app crash kore, tai check korar jonno
  static const List<String> _types = ["Income", "Expense"];
  static const List<String> _categories = [
    "Food",
    "Transport",
    "Shopping",
    "Health",
    "Salary",
    "Others",
  ];

  @override
  void initState() {
    super.initState();

    if (widget.transaction != null) {
      titleController.text = widget.transaction!.title;

      amountController.text = widget.transaction!.amount.toString();

      if (_types.contains(widget.transaction!.type)) {
        selectedType = widget.transaction!.type;
      }

      if (_categories.contains(widget.transaction!.category)) {
        selectedCategory = widget.transaction!.category;
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        title: Text(
          widget.transaction == null ? "Add Transaction" : "Edit Transaction",
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 10),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.deepOrange,
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 35,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  widget.transaction == null
                      ? "New Transaction"
                      : "Edit Transaction",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                TextFormField(
                  controller: titleController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter title";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "Title",
                    prefixIcon: const Icon(Icons.title),
                    filled: true,
                    fillColor: Colors.orange.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter amount";
                    }
                    final parsed = double.tryParse(value.trim());
                    if (parsed == null || !parsed.isFinite) {
                      return "Enter a valid number";
                    }
                    if (parsed <= 0) {
                      return "Amount must be greater than 0";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "Amount",
                    prefixIcon: const Icon(Icons.currency_exchange),
                    filled: true,
                    fillColor: Colors.orange.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: "Transaction Type",
                    prefixIcon: const Icon(Icons.swap_horiz),
                    filled: true,
                    fillColor: Colors.orange.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Income", child: Text("Income")),

                    DropdownMenuItem(value: "Expense", child: Text("Expense")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedType = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: "Category",
                    prefixIcon: const Icon(Icons.category),
                    filled: true,
                    fillColor: Colors.orange.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Food", child: Text("Food")),

                    DropdownMenuItem(
                      value: "Transport",
                      child: Text("Transport"),
                    ),

                    DropdownMenuItem(
                      value: "Shopping",
                      child: Text("Shopping"),
                    ),

                    DropdownMenuItem(value: "Health", child: Text("Health")),

                    DropdownMenuItem(value: "Salary", child: Text("Salary")),

                    DropdownMenuItem(value: "Others", child: Text("Others")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),

                const SizedBox(height: 30),

                SizedBox(
                  height: 58,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saveTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      widget.transaction == null
                          ? "Save Transaction"
                          : "Update Transaction",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
