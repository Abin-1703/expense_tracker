import 'package:flutter/material.dart';

import '../app_utils.dart';
import '../models/expense_record.dart';
import '../transaction_tile.dart';

class ExpensesPage extends StatefulWidget {
  final List<ExpenseRecord> records;
  final List<String> categories;
  final void Function(String category, double amount, DateTime date, String note,)
  onAddExpense;

  final void Function(ExpenseRecord record) onDeleteExpense;

  const ExpensesPage({
    super.key,
    required this.records,
    required this.categories,
    required this.onAddExpense,
    required this.onDeleteExpense,
  });

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  late String selectedCategory;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.categories.first;
  }

  Future<void> chooseDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  void addExpense() {
    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an expense amount greater than zero.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    widget.onAddExpense(selectedCategory, amount, selectedDate,  noteController.text.trim());

    amountController.clear();
    noteController.clear();

    setState(() {
      selectedDate = DateTime.now();
      selectedCategory = widget.categories.first;
    });
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sorted = newestFirst(widget.records, (r) => r.date);
    final monthRecords =
    widget.records.where((r) => isThisMonth(r.date)).toList();
    final monthTotal =
    monthRecords.fold(0.0, (total, r) => total + r.amount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kExpenseCard,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Spent this month',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                rupees(monthTotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${monthRecords.length} records',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add expense',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Amount',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
                Row(
                  children: [
                    const Text(
                      '₹',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: '0',
                          filled: false,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Category',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.9,
                  children: widget.categories.map((category) {
                    final style = categoryStyle(category);
                    final selected = category == selectedCategory;

                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected ? kPrimary : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? kPrimary : kBorder,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              style.icon,
                              size: 24,
                              color: selected ? Colors.white : style.color,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: selected ? Colors.white : kInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'Lunch with friends',
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: chooseDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(friendlyDate(selectedDate)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: const BorderSide(color: Color(0xFFD9E6F0)),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: addExpense,
                  icon: const Icon(Icons.add),
                  label: const Text('Add expense'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'History',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${widget.records.length} records',
              style: const TextStyle(
                fontSize: 13,
                color: kPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (sorted.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('No expenses yet. Add your first one above.'),
            ),
          )
        else
          ...sorted.map((record) {
            return TransactionTile(
              title: record.category,
              date: record.date,
              amount: record.amount,
              isIncome: false,
              style: categoryStyle(record.category),
              note: record.note,
              recordId: record,
              onDelete: () => widget.onDeleteExpense(record),
            );
          }),
      ],
    );
  }
}