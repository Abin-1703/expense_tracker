import 'package:flutter/material.dart';

import 'app_utils.dart';

class TransactionTile extends StatelessWidget {
  final String title;
  final DateTime date;
  final double amount;
  final bool isIncome;
  final IconStyle style;
  final String note;

  // Only needed on pages where deleting is allowed
  final Object? recordId;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.isIncome,
    required this.style,
    this.note = '',
    this.recordId,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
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
    );

    // No delete action given (like Home's recent list): show the plain card
    if (onDelete == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: card,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Dismissible(
          key: ObjectKey(recordId),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onDelete!(),
          background: Container(
            color: kExpenseRed,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          child: card,
        ),
      ),
    );
  }
}