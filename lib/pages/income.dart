import 'package:flutter/material.dart';

import '../app_utils.dart';
import '../models/income_record.dart';
import '../transaction_tile.dart';

class IncomePage extends StatefulWidget {
  final void Function(String source, double amount, DateTime date) onAddIncome;
  final void Function(IncomeRecord record) onDeleteIncome;
  final List<IncomeRecord> records;

  const IncomePage({
    super.key,
    required this.onAddIncome,
    required this.records,
    required this.onDeleteIncome,
  });

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  static const quickSources = ['Salary', 'Freelance', 'Gift'];

  final sourceController = TextEditingController();
  final amountController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  Future<void> pickDate() async {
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

  void addIncome() {
    final source = sourceController.text.trim();
    final amount = double.tryParse(amountController.text.trim());

    if (source.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an income source and a valid amount.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    widget.onAddIncome(source, amount, selectedDate);

    setState(() {
      sourceController.clear();
      amountController.clear();
    });
  }

  @override
  void dispose() {
    sourceController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monthRecords =
    widget.records.where((r) => isThisMonth(r.date)).toList();
    final monthTotal =
    monthRecords.fold(0.0, (total, r) => total + r.amount);
    final sorted = newestFirst(widget.records, (r) => r.date);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kIncomeCard,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Income this month',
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
                  'Add income',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: quickSources.map((source) {
                    final selected = sourceController.text.trim().toLowerCase() ==
                        source.toLowerCase();

                    return ChoiceChip(
                      label: Text(source),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: kIncomeCard,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: kBorder),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : kInk,
                      ),
                      onSelected: (_) {
                        setState(() {
                          sourceController.text = source;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sourceController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Income source',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                    prefixIcon: Icon(Icons.currency_rupee),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: pickDate,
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
                  onPressed: addIncome,
                  icon: const Icon(Icons.add),
                  label: const Text('Add income'),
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
              child: Text('No income yet. Add your first one above.'),
            ),
          )
        else
          ...sorted.map((record) {
            return TransactionTile(
              title: record.source,
              date: record.date,
              amount: record.amount,
              isIncome: true,
              style: incomeStyle(record.source),
              recordId: record,
              onDelete: () => widget.onDeleteIncome(record),
            );
          }),
      ],
    );
  }
}