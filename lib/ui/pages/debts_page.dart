import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../models/debt.dart';
import '../widgets/debt_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/search_field.dart';
import 'debt_form_page.dart';

class DebtsPage extends StatefulWidget {
  const DebtsPage({super.key});

  @override
  State<DebtsPage> createState() => _DebtsPageState();
}

class _DebtsPageState extends State<DebtsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DebtType? _selectedType;
  int _activeStatusTab = 0; // 0: Unpaid (Active), 1: Paid (Settled)

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trackerController = AppControllers.of(context).trackerController;
    final settingsController = AppControllers.of(context).settingsController;

    return AnimatedBuilder(
      animation: Listenable.merge([trackerController, settingsController]),
      builder: (context, _) {
        final symbol = settingsController.currency;

        // Apply filters
        final filteredList = trackerController.debts.where((debt) {
          final matchesSearch = debt.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              debt.person.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              debt.notes.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesType = _selectedType == null || debt.type == _selectedType;
          final matchesStatus = (_activeStatusTab == 0 && !debt.isPaid) ||
              (_activeStatusTab == 1 && debt.isPaid);
          return matchesSearch && matchesType && matchesStatus;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search debts & people...',
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
            _buildTypeFilter(context),
            _buildStatusTabs(context),
            const SizedBox(height: 10),
            Expanded(
              child: filteredList.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: EmptyStateCard(
                          icon: _activeStatusTab == 0
                              ? Icons.assignment_turned_in_rounded
                              : Icons.playlist_remove_rounded,
                          title: _activeStatusTab == 0
                              ? 'All caught up!'
                              : 'No settled debts',
                          message: _activeStatusTab == 0
                              ? 'No outstanding debts or receivables found.'
                              : 'Settled debts will be listed here after being paid.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final debt = filteredList[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DebtCard(
                            debt: debt,
                            currencySymbol: symbol,
                            onTogglePaid: (isPaid) =>
                                trackerController.toggleDebtPaid(debt, isPaid),
                            onTap: () => _openDebtForm(context, debt),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTypeFilter(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          _buildFilterChip<DebtType?>(
            label: 'All Debts',
            value: null,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
          const SizedBox(width: 8),
          _buildFilterChip<DebtType?>(
            label: 'I Owe (Payable)',
            value: DebtType.debt,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
          const SizedBox(width: 8),
          _buildFilterChip<DebtType?>(
            label: 'Owed Me (Receivable)',
            value: DebtType.receivable,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTabs(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _activeStatusTab = 0),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _activeStatusTab == 0 ? theme.colorScheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Active',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _activeStatusTab == 0 ? Colors.white : theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _activeStatusTab = 1),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _activeStatusTab == 1 ? theme.colorScheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Settled',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _activeStatusTab == 1 ? Colors.white : theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip<T>({
    required String label,
    required T value,
    required T groupValue,
    required ValueChanged<T> onSelected,
  }) {
    final isSelected = value == groupValue;
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      selectedColor: theme.colorScheme.primary,
      backgroundColor: theme.brightness == Brightness.dark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.black.withValues(alpha: 0.04),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: isSelected
            ? Colors.white
            : theme.textTheme.bodyMedium?.color,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? Colors.transparent
              : theme.brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      showCheckmark: false,
    );
  }

  void _openDebtForm(BuildContext context, Debt debt) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DebtFormPage(debt: debt),
      ),
    );
  }
}
