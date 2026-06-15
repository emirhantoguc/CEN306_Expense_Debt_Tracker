import 'package:flutter/material.dart';

import '../../core/utils/date_formatters.dart';
import '../../models/debt.dart';
import 'app_surface_card.dart';

class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.debt,
    required this.currencySymbol,
    required this.onTogglePaid,
    this.onTap,
  });

  final Debt debt;
  final String currencySymbol;
  final ValueChanged<bool> onTogglePaid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isOwedToOthers = debt.type == DebtType.debt;
    final color = debt.type.color;
    final isPaid = debt.isPaid;
    final now = DateTime.now();
    final isOverdue = debt.dueDate != null &&
        debt.dueDate!.isBefore(now) &&
        !isSameDate(debt.dueDate!, now) &&
        !isPaid;

    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          IconButton(
            onPressed: () => onTogglePaid(!isPaid),
            icon: Icon(
              isPaid ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isPaid ? const Color(0xFF10B981) : color,
              size: 24,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              debt.type.icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        decoration: isPaid ? TextDecoration.lineThrough : null,
                        color: isPaid ? Colors.grey : null,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      isOwedToOthers ? 'To: ${debt.person}' : 'From: ${debt.person}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isPaid ? Colors.grey : null,
                          ),
                    ),
                    if (debt.dueDate != null) ...[
                      Text('•', style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        'Due: ${formatDate(debt.dueDate!)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isOverdue ? const Color(0xFFEF4444) : null,
                              fontWeight: isOverdue ? FontWeight.w700 : null,
                            ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${debt.amount.toStringAsFixed(2)} $currencySymbol',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isPaid ? Colors.grey : color,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      decoration: isPaid ? TextDecoration.lineThrough : null,
                    ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isPaid
                      ? const Color(0xFF10B981).withValues(alpha: 0.1)
                      : isOverdue
                          ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                          : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isPaid
                      ? 'PAID'
                      : isOverdue
                          ? 'OVERDUE'
                          : isOwedToOthers
                              ? 'OWED'
                              : 'OWED ME',
                  style: TextStyle(
                    color: isPaid
                        ? const Color(0xFF10B981)
                        : isOverdue
                            ? const Color(0xFFEF4444)
                            : color,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
