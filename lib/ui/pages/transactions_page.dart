import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../models/transaction.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/search_field.dart';
import '../widgets/transaction_card.dart';
import 'transaction_form_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  TransactionCategory? _selectedCategory;
  TransactionType? _selectedType;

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
        final filteredList = trackerController.transactions.where((tx) {
          final matchesSearch = tx.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              tx.notes.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesCategory = _selectedCategory == null || tx.category == _selectedCategory;
          final matchesType = _selectedType == null || tx.type == _selectedType;
          return matchesSearch && matchesCategory && matchesType;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search transactions...',
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
            _buildTypeFilter(),
            _buildCategoryFilter(context),
            const SizedBox(height: 10),
            Expanded(
              child: filteredList.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: EmptyStateCard(
                          icon: Icons.search_off_rounded,
                          title: 'No results found',
                          message: 'Try modifying your search queries or active filters.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final tx = filteredList[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TransactionCard(
                            transaction: tx,
                            currencySymbol: symbol,
                            onTap: () => _openTransaction(context, tx),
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

  Widget _buildTypeFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          _buildFilterChip<TransactionType?>(
            label: 'All Types',
            value: null,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
          const SizedBox(width: 8),
          _buildFilterChip<TransactionType?>(
            label: 'Income Only',
            value: TransactionType.income,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
          const SizedBox(width: 8),
          _buildFilterChip<TransactionType?>(
            label: 'Expense Only',
            value: TransactionType.expense,
            groupValue: _selectedType,
            onSelected: (val) => setState(() => _selectedType = val),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: TransactionCategory.values.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildFilterChip<TransactionCategory?>(
                label: 'All Categories',
                value: null,
                groupValue: _selectedCategory,
                onSelected: (val) => setState(() => _selectedCategory = val),
              ),
            );
          }

          final cat = TransactionCategory.values[index - 1];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _buildFilterChip<TransactionCategory?>(
              label: cat.label,
              value: cat,
              groupValue: _selectedCategory,
              onSelected: (val) => setState(() => _selectedCategory = val),
              icon: Icon(cat.icon, size: 14, color: _selectedCategory == cat ? Colors.white : cat.color),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChip<T>({
    required String label,
    required T value,
    required T groupValue,
    required ValueChanged<T> onSelected,
    Widget? icon,
  }) {
    final isSelected = value == groupValue;
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon,
            const SizedBox(width: 4),
          ],
          Text(label),
        ],
      ),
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

  void _openTransaction(BuildContext context, Transaction tx) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(transaction: tx),
      ),
    );
  }
}
