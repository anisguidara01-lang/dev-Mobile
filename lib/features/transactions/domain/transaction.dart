enum TransactionType { income, expense }

class ExpenseTransaction {
  const ExpenseTransaction({
    required this.id,
    required this.amountMilli,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  final String id;
  /// TND stored as thousandths so the currency's three decimal places stay exact.
  final int amountMilli;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final String note;
}
