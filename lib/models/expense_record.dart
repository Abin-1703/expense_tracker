class ExpenseRecord {
  final String category;
  final double amount;
  final DateTime date;
  final String note;

  const ExpenseRecord({
    required this.category,
    required this.amount,
    required this.date,
    this.note = '',
  });
}