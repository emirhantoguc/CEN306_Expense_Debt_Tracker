import 'package:flutter/material.dart';

import '../../core/utils/date_formatters.dart';
import '../../models/transaction.dart';
import 'app_surface_card.dart';

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.transaction,
    required this.currencySymbol,
    this.onTap,
  });

  final Transaction transaction;
  final String currencySymbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cat = transaction.category;
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final amountPrefix = isIncome ? '+' : '-';

    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: cat.color.withValues(alpha: 0.12),
            child: Icon(
              cat.icon,
              color: cat.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      cat.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cat.color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '•',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      formatDate(transaction.date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                if (transaction.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    transaction.notes,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$amountPrefix${transaction.amount.toStringAsFixed(2)} $currencySymbol',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
          ),
        ],
      ),
    );
  }
}
