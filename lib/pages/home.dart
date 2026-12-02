import 'package:flutter/material.dart';

import '../app_utils.dart';
import '../budget_card.dart';
import '../models/expense_record.dart';
import '../transaction_tile.dart';

class HomePage extends StatelessWidget {
  final TextEditingController spendingLimitController;

  final double income;
  final double spendingLimit;
  final double totalExpenses;
  final double remainingBudget;
  final double savings;

  final Map<String, double> categoryTotals;
  final List<ExpenseRecord> expenses;

  final Future<bool> Function() onSaveBudget;

  const HomePage({
    super.key,
    required this.spendingLimitController,
    required this.income,
    required this.spendingLimit,
    required this.totalExpenses,
    required this.remainingBudget,
    required this.savings,
    required this.categoryTotals,
    required this.expenses,
    required this.onSaveBudget,
  });

  static const monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  void editLimit(BuildContext context) {
    spendingLimitController.text =
    spendingLimit > 0 ? spendingLimit.toStringAsFixed(0) : '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Monthly spending limit',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: spendingLimitController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Spending limit',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final saved = await onSaveBudget();
                  if (saved && sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                },
                child: const Text('Save limit'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final recent = newestFirst(expenses, (r) => r.date).take(3).toList();
    final categories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined,
                  color: kPrimary, size: 20),
              const SizedBox(width: 8),
              Text(
                '${monthNames[now.month - 1]} ${now.year}',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit spending limit',
                onPressed: () => editLimit(context),
                icon: const Icon(Icons.edit_outlined, color: kPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BudgetHeroCard(
            remaining: remainingBudget,
            spent: totalExpenses,
            limit: spendingLimit,
          ),
          if (spendingLimit == 0)
            TextButton.icon(
              onPressed: () => editLimit(context),
              icon: const Icon(Icons.add),
              label: const Text('Set monthly limit'),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Income',
                  amount: income,
                  icon: Icons.arrow_downward,
                  color: kIncomeGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  title: 'Expenses',
                  amount: totalExpenses,
                  icon: Icons.arrow_upward,
                  color: kExpenseRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.savings_outlined, color: kPrimary),
              title: const Text('Savings this month'),
              trailing: Text(
                rupees(savings),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: savings >= 0 ? kIncomeGreen : kExpenseRed,
                ),
              ),
            ),
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Spending by category',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  children: categories.map((entry) {
                    return _CategoryBar(
                      category: entry.key,
                      amount: entry.value,
                      share: totalExpenses > 0 ? entry.value / totalExpenses : 0,
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Recent expenses',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...recent.map((record) {
              return TransactionTile(
                title: record.category,
                date: record.date,
                amount: record.amount,
                isIncome: false,
                style: categoryStyle(record.category),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String category;
  final double amount;
  final double share;

  const _CategoryBar({
    required this.category,
    required this.amount,
    required this.share,
  });

  @override
  Widget build(BuildContext context) {
    final color = categoryStyle(category).color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category),
              Text(
                rupees(amount),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: share.clamp(0.0, 1.0).toDouble(),
              minHeight: 6,
              backgroundColor: const Color(0xFFE8F0F7),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}