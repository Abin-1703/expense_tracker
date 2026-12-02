import 'package:flutter/material.dart';

// ---------- Colors (change the look of the whole app from here) ----------
const kPrimary = Color(0xFF4A90C2);
const kInk = Color(0xFF243447);
const kMuted = Color(0xFF7B8A99);
const kBackground = Color(0xFFF4F8FC);
const kBorder = Color(0xFFE3ECF4);
const kIncomeGreen = Color(0xFF2E7D32);
const kIncomeCard = Color(0xFF2E8B57);
const kExpenseRed = Color(0xFFC62828);
const kExpenseCard = Color(0xFFD9534F);
const kWarning = Color(0xFFE08A1E);

// ---------- Date helpers ----------
String formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day.toString().padLeft(2, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.year}';
}

String friendlyDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return formatDate(date);
}

bool isThisMonth(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year && date.month == now.month;
}

// ---------- Money formatting: 45000 -> ₹45,000 and 100000 -> ₹1,00,000 ----------
String rupees(double amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().round().toString();
  String grouped;

  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];

    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);

    grouped = '${parts.join(',')},$lastThree';
  }

  return '${isNegative ? '-' : ''}₹$grouped';
}

// ---------- Newest first (without changing the saved list) ----------
List<T> newestFirst<T>(List<T> items, DateTime Function(T) dateOf) {
  final indexed = items.asMap().entries.toList();
  indexed.sort((a, b) {
    final byDate = dateOf(b.value).compareTo(dateOf(a.value));
    return byDate != 0 ? byDate : b.key.compareTo(a.key);
  });
  return indexed.map((e) => e.value).toList();
}

// ---------- Icons and colors per category / income source ----------
class IconStyle {
  final IconData icon;
  final Color color;
  final Color background;

  const IconStyle(this.icon, this.color, this.background);
}

IconStyle categoryStyle(String category) {
  switch (category) {
    case 'Food':
      return const IconStyle(
        Icons.restaurant,
        Color(0xFFB26A00),
        Color(0xFFFFF1DC),
      );
    case 'Rent':
      return const IconStyle(
        Icons.home_outlined,
        Color(0xFF2B6A99),
        Color(0xFFE3F0FA),
      );
    case 'Transport':
      return const IconStyle(
        Icons.directions_bus_outlined,
        Color(0xFF5E35B1),
        Color(0xFFEDE7F6),
      );
    default:
      return const IconStyle(
        Icons.more_horiz,
        Color(0xFF546E7A),
        Color(0xFFECEFF1),
      );
  }
}

IconStyle incomeStyle(String source) {
  final s = source.toLowerCase();
  const bg = Color(0xFFE3F7EC);

  if (s.contains('salary')) {
    return const IconStyle(Icons.work_outline, kIncomeGreen, bg);
  }
  if (s.contains('freelance')) {
    return const IconStyle(Icons.laptop_mac, kIncomeGreen, bg);
  }
  if (s.contains('gift')) {
    return const IconStyle(Icons.card_giftcard, kIncomeGreen, bg);
  }
  return const IconStyle(Icons.payments_outlined, kIncomeGreen, bg);
}
