import 'package:flutter/material.dart';

import 'app_utils.dart';

// Big card at the top of Home
class BudgetHeroCard extends StatelessWidget {
  final double remaining;
  final double spent;
  final double limit;

  const BudgetHeroCard({
    super.key,
    required this.remaining,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final hasLimit = limit > 0;
    final used = hasLimit ? spent / limit : 0.0;

    final Color cardColor = used > 1
        ? kExpenseRed
        : used >= 0.8
        ? kWarning
        : kPrimary;

    final String status = !hasLimit
        ? 'No limit set'
        : used > 1
        ? 'Over budget'
        : used >= 0.8
        ? 'Near limit'
        : 'Within budget';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Remaining budget',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            hasLimit ? rupees(remaining) : '—',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: used.clamp(0.0, 1.0).toDouble(),
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasLimit
                    ? '${rupees(spent)} of ${rupees(limit)}'
                    : 'Set a limit for this month',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Small cards for Income / Expenses
class SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(title, style: TextStyle(color: color, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              rupees(amount),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: kInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
