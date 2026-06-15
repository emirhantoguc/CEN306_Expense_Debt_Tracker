import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../controllers/tracker_controller.dart';
import '../widgets/gradient_background.dart';
import 'dashboard_page.dart';
import 'transactions_page.dart';
import 'debts_page.dart';
import 'settings_page.dart';
import 'transaction_form_page.dart';
import 'debt_form_page.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key});

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final trackerController = AppControllers.of(context).trackerController;

    final pages = <Widget>[
      const DashboardPage(),
      const TransactionsPage(),
      const DebtsPage(),
      const SettingsPage(),
    ];

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: IndexedStack(index: _selectedIndex, children: pages),
        ),
        floatingActionButton: _buildFloatingActionButton(context),
        bottomNavigationBar: _BottomBar(
          selectedIndex: _selectedIndex,
          trackerController: trackerController,
          onSelected: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton(BuildContext context) {
    if (_selectedIndex == 3) return null; // Settings tab doesn't need FAB

    final isDebtTab = _selectedIndex == 2;

    return FloatingActionButton.extended(
      onPressed: () {
        if (isDebtTab) {
          _openDebtForm(context);
        } else {
          _openTransactionForm(context);
        }
      },
      icon: Icon(isDebtTab ? Icons.person_add_rounded : Icons.add_card_rounded),
      label: Text(isDebtTab ? 'New Debt' : 'New Transaction'),
    );
  }

  Future<void> _openTransactionForm(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TransactionFormPage()),
    );
  }

  Future<void> _openDebtForm(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DebtFormPage()),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.trackerController,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final TrackerController trackerController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: trackerController,
      builder: (context, _) {
        final unpaidDebtsCount = trackerController.debts.where((d) => !d.isPaid).length;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.space_dashboard_rounded),
                  label: 'Dashboard',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.receipt_long_rounded),
                  label: 'Transactions',
                ),
                NavigationDestination(
                  icon: Badge.count(
                    count: unpaidDebtsCount,
                    isLabelVisible: unpaidDebtsCount > 0,
                    child: const Icon(Icons.handshake_rounded),
                  ),
                  label: 'Debts',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.tune_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
