import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../controllers/tracker_controller.dart';
import '../../models/transaction.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/transaction_card.dart';
import 'transaction_form_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trackerController = AppControllers.of(context).trackerController;
    final settingsController = AppControllers.of(context).settingsController;

    return AnimatedBuilder(
      animation: Listenable.merge([trackerController, settingsController]),
      builder: (context, _) {
        final symbol = settingsController.currency;
        final recentTransactions = trackerController.transactions.take(3).toList();
        final categoryMap = trackerController.categoryBreakdown;
        final totalExp = trackerController.totalExpenses;

        return RefreshIndicator(
          onRefresh: trackerController.loadData,
          child: ListView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            children: [
              _BalanceHero(
                netBalance: trackerController.netBalance,
                totalIncome: trackerController.totalIncome,
                totalExpenses: trackerController.totalExpenses,
                currencySymbol: symbol,
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 0.92,
                children: [
                  StatCard(
                    label: 'Total Income',
                    value: '${trackerController.totalIncome.toStringAsFixed(0)} $symbol',
                    icon: Icons.trending_up_rounded,
                    accent: const Color(0xFF10B981),
                  ),
                  StatCard(
                    label: 'Total Expenses',
                    value: '${trackerController.totalExpenses.toStringAsFixed(0)} $symbol',
                    icon: Icons.trending_down_rounded,
                    accent: const Color(0xFFEF4444),
                  ),
                  StatCard(
                    label: 'Active Debts',
                    value: '${trackerController.activeDebtsAmount.toStringAsFixed(0)} $symbol',
                    icon: Icons.call_made_rounded,
                    accent: const Color(0xFFF59E0B),
                  ),
                  StatCard(
                    label: 'Receivables',
                    value: '${trackerController.activeReceivablesAmount.toStringAsFixed(0)} $symbol',
                    icon: Icons.call_received_rounded,
                    accent: const Color(0xFF3B82F6),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (totalExp > 0 && categoryMap.isNotEmpty) ...[
                Text(
                  'Expense Breakdown',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                AppSurfaceCard(
                  child: Column(
                    children: categoryMap.entries.map((entry) {
                      final cat = entry.key;
                      final amt = entry.value;
                      final ratio = (amt / totalExp).clamp(0.0, 1.0);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(cat.icon, size: 18, color: cat.color),
                                const SizedBox(width: 8),
                                Text(
                                  cat.label,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                Text(
                                  '${amt.toStringAsFixed(2)} $symbol (${(ratio * 100).toStringAsFixed(1)}%)',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 6,
                                color: cat.color,
                                backgroundColor: cat.color.withValues(alpha: 0.12),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Row(
                children: [
                  Text(
                    'Recent Transactions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${trackerController.transactions.length} total',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (recentTransactions.isEmpty)
                const EmptyStateCard(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'No transactions yet',
                  message: 'Add an expense or income and it will be displayed here.',
                )
              else
                ...recentTransactions.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TransactionCard(
                      transaction: tx,
                      currencySymbol: symbol,
                      onTap: () => _openTransaction(context, tx),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openTransaction(BuildContext context, Transaction tx) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(transaction: tx),
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({
    required this.netBalance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.currencySymbol,
  });

  final double netBalance;
  final double totalIncome;
  final double totalExpenses;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final isNegative = netBalance < 0;
    final primaryColor = isNegative ? const Color(0xFFEF4444) : Theme.of(context).colorScheme.primary;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total Balance',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              Icon(
                isNegative ? Icons.warning_amber_rounded : Icons.account_balance_wallet_rounded,
                color: primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${netBalance.toStringAsFixed(2)} $currencySymbol',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.white10),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.arrow_downward, color: Color(0xFF10B981), size: 14),
                        SizedBox(width: 4),
                        Text('Income', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${totalIncome.toStringAsFixed(2)} $currencySymbol',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.arrow_upward, color: Color(0xFFEF4444), size: 14),
                          SizedBox(width: 4),
                          Text('Expenses', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${totalExpenses.toStringAsFixed(2)} $currencySymbol',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ],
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
