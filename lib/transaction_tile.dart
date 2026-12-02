import 'package:flutter/material.dart';

import 'app_utils.dart';

class TransactionTile extends StatelessWidget {
  final String title;
  final DateTime date;
  final double amount;
  final bool isIncome;
  final String note;
  final IconStyle style;

  const TransactionTile({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.isIncome,
    this.note = '',
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: style.background,
            child: Icon(style.icon, color: style.color),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            note.isEmpty ? friendlyDate(date) : '$note · ${friendlyDate(date)}',
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}${rupees(amount)}',
            style: TextStyle(
              color: isIncome ? kIncomeGreen : kExpenseRed,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
