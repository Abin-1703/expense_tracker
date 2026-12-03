import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import 'pages/home.dart';
import 'pages/income.dart';
import 'models/income_record.dart';
import 'models/expense_record.dart';
import 'pages/expense.dart';
import 'app_utils.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final spendingLimitController = TextEditingController();

  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  int currentIndex = 0;

  double spendingLimit = 0;

  final List<String> categories = ['Food', 'Rent', 'Transport', 'Others'];

  final List<ExpenseRecord> expenseRecords = [];
  final List<IncomeRecord> incomeRecords = [];

  double get monthlyIncome => incomeRecords
      .where((r) => isThisMonth(r.date))
      .fold(0.0, (total, r) => total + r.amount);

  double get monthlyExpenses => expenseRecords
      .where((r) => isThisMonth(r.date))
      .fold(0.0, (total, r) => total + r.amount);

  Map<String, double> get monthlyCategoryTotals {
    final totals = <String, double>{};
    for (final r in expenseRecords.where((r) => isThisMonth(r.date))) {
      totals[r.category] = (totals[r.category] ?? 0) + r.amount;
    }
    return totals;
  }

  double get remainingBudget => spendingLimit - monthlyExpenses;

  double get savings => monthlyIncome - monthlyExpenses;

  Widget getSelectedPage() {
    switch (currentIndex) {
      case 0:
        return HomePage(
          spendingLimitController: spendingLimitController,
          income: monthlyIncome,
          spendingLimit: spendingLimit,
          totalExpenses: monthlyExpenses,
          remainingBudget: remainingBudget,
          savings: savings,
          categoryTotals: monthlyCategoryTotals,
          expenses: expenseRecords,
          onSaveBudget: saveBudget,
        );

      case 1:
        return IncomePage(
          records: incomeRecords,
          onAddIncome: (source, amount, date) async {
            setState(() {
              incomeRecords.add(
                IncomeRecord(source: source, amount: amount, date: date),
              );
            });

            await saveIncomeRecords();
          },
          onDeleteIncome: deleteIncome,
        );

      case 2:
        return ExpensesPage(
          records: expenseRecords,
          categories: categories,
          onAddExpense: (category, amount, date, note) async {
            setState(() {
              expenseRecords.add(
                ExpenseRecord(
                  category: category,
                  amount: amount,
                  date: date,
                  note: note,
                ),
              );
            });

            await saveExpenseRecords();
          },
          onDeleteExpense: deleteExpense,
        );

      default:
        return const Center(child: Text('Home'));
    }
  }

  void showMessage(String message) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String get budgetKey {
    final now = DateTime.now();
    return 'spending_limit_${now.year}_${now.month}';
  }

  @override
  void initState() {
    super.initState();
    loadBudget();
    loadRecords();
  }

  Future<void> loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLimit = prefs.getDouble(budgetKey) ?? 0;

    setState(() {
      spendingLimit = savedLimit;
      spendingLimitController.text = savedLimit == 0
          ? ''
          : savedLimit.toString();
    });
  }

  Future<bool> saveBudget() async {
    final enteredSpendingLimit = double.tryParse(
      spendingLimitController.text.trim(),
    );

    if (enteredSpendingLimit == null || enteredSpendingLimit < 0) {
      showMessage('Enter a valid spending limit.');
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(budgetKey, enteredSpendingLimit);

    setState(() {
      spendingLimit = enteredSpendingLimit;
      spendingLimitController.clear();
    });

    showMessage('Spending limit saved for this month.');
    return true;
  }

  @override
  void dispose() {
    spendingLimitController.dispose();
    super.dispose();
  }

  static const String incomeRecordsKey = 'income_records';
  static const String expenseRecordsKey = 'expense_records';

  Future<void> saveIncomeRecords() async {
    final prefs = await SharedPreferences.getInstance();

    final records = incomeRecords.map((record) {
      return {
        'source': record.source,
        'amount': record.amount,
        'date': record.date.toIso8601String(),
      };
    }).toList();

    await prefs.setString(incomeRecordsKey, jsonEncode(records));
  }

  Future<void> saveExpenseRecords() async {
    final prefs = await SharedPreferences.getInstance();

    final records = expenseRecords.map((record) {
      return {
        'category': record.category,
        'amount': record.amount,
        'date': record.date.toIso8601String(),
        'note': record.note,
      };
    }).toList();

    await prefs.setString(expenseRecordsKey, jsonEncode(records));
  }

  Future<void> deleteExpense(ExpenseRecord record) async {
    setState(() {
      expenseRecords.remove(record);
    });
    await saveExpenseRecords();

    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 3),
          content: const Text('Expense deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              setState(() {
                expenseRecords.add(record);
              });
              await saveExpenseRecords();
            },
          ),
        ),
      );
  }

  Future<void> deleteIncome(IncomeRecord record) async {
    setState(() {
      incomeRecords.remove(record);
    });
    await saveIncomeRecords();

    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 3),
          content: const Text('Expense deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              setState(() {
                incomeRecords.add(record);
              });
              await saveIncomeRecords();
            },
          ),
        ),
      );
  }

  Future<void> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();

    final savedIncome =
        jsonDecode(prefs.getString(incomeRecordsKey) ?? '[]') as List<dynamic>;

    final savedExpenses =
        jsonDecode(prefs.getString(expenseRecordsKey) ?? '[]') as List<dynamic>;

    setState(() {
      incomeRecords
        ..clear()
        ..addAll(
          savedIncome.map((item) {
            return IncomeRecord(
              source: item['source'] as String,
              amount: (item['amount'] as num).toDouble(),
              date: DateTime.parse(item['date'] as String),
            );
          }),
        );

      expenseRecords
        ..clear()
        ..addAll(
          savedExpenses.map((item) {
            return ExpenseRecord(
              category: item['category'] as String,
              amount: (item['amount'] as num).toDouble(),
              date: DateTime.parse(item['date'] as String),
              note: (item['note'] as String?) ?? '',
            );
          }),
        );
    });
  }

  @override
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: kBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: kBackground,
          foregroundColor: kInk,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: kInk,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: kBorder),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFD9F0FF),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Expense Tracker')),
        body: getSelectedPage(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label: 'Income',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Expenses',
            ),
          ],
        ),
      ),
    );
  }
}
