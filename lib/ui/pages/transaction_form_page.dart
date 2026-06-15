import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../controllers/tracker_controller.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/transaction.dart';
import '../widgets/gradient_background.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key, this.transaction});

  final Transaction? transaction;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  late TransactionType _type;
  late TransactionCategory _category;
  late DateTime _date;

  bool get _isEditMode => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;

    _titleController = TextEditingController(text: tx?.title ?? '');
    _amountController = TextEditingController(text: tx?.amount.toString() ?? '');
    _notesController = TextEditingController(text: tx?.notes ?? '');

    _type = tx?.type ?? TransactionType.expense;
    _category = tx?.category ?? TransactionCategory.food;
    _date = tx?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trackerController = AppControllers.of(context).trackerController;
    final theme = Theme.of(context);

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_isEditMode ? 'Edit Transaction' : 'New Transaction'),
          actions: [
            if (_isEditMode)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                onPressed: () => _confirmDelete(context, trackerController),
              ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildTypeSelector(),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Icon(Icons.attach_money_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an amount';
                    }
                    final parsed = double.tryParse(value);
                    if (parsed == null || parsed <= 0) {
                      return 'Please enter a valid positive amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildCategoryDropdown(theme),
                const SizedBox(height: 16),
                _buildDatePicker(theme),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    prefixIcon: Icon(Icons.notes_rounded),
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => _saveForm(trackerController),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _isEditMode ? 'Save Changes' : 'Create Transaction',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _TypeButton(
              label: 'Expense',
              isSelected: _type == TransactionType.expense,
              color: const Color(0xFFEF4444),
              onTap: () {
                setState(() {
                  _type = TransactionType.expense;
                  // Auto-adjust default category for expenses if it was salary
                  if (_category == TransactionCategory.salary) {
                    _category = TransactionCategory.food;
                  }
                });
              },
            ),
          ),
          Expanded(
            child: _TypeButton(
              label: 'Income',
              isSelected: _type == TransactionType.income,
              color: const Color(0xFF10B981),
              onTap: () {
                setState(() {
                  _type = TransactionType.income;
                  // Auto-adjust default category for incomes
                  _category = TransactionCategory.salary;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(ThemeData theme) {
    // Show appropriate categories based on selected type
    final availableCategories = _type == TransactionType.income
        ? [TransactionCategory.salary, TransactionCategory.other]
        : TransactionCategory.values.where((c) => c != TransactionCategory.salary).toList();

    return DropdownButtonFormField<TransactionCategory>(
      value: _category,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.category_rounded),
      ),
      items: availableCategories.map((cat) {
        return DropdownMenuItem<TransactionCategory>(
          value: cat,
          child: Row(
            children: [
              Icon(cat.icon, color: cat.color, size: 20),
              const SizedBox(width: 12),
              Text(cat.label),
            ],
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() => _category = val);
        }
      },
    );
  }

  Widget _buildDatePicker(ThemeData theme) {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date',
          prefixIcon: Icon(Icons.calendar_month_rounded),
        ),
        child: Text(
          formatDate(_date),
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _saveForm(TrackerController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text;
    final amount = double.parse(_amountController.text);
    final notes = _notesController.text;

    try {
      if (_isEditMode) {
        await controller.updateTransaction(
          original: widget.transaction!,
          title: title,
          amount: amount,
          category: _category,
          type: _type,
          date: _date,
          notes: notes,
        );
      } else {
        await controller.addTransaction(
          title: title,
          amount: amount,
          category: _category,
          type: _type,
          date: _date,
          notes: notes,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving transaction: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, TrackerController controller) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text('Are you sure you want to permanently delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await controller.deleteTransaction(widget.transaction!.id!);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
