import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../controllers/tracker_controller.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/debt.dart';
import '../widgets/gradient_background.dart';

class DebtFormPage extends StatefulWidget {
  const DebtFormPage({super.key, this.debt});

  final Debt? debt;

  @override
  State<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends State<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _personController;
  late final TextEditingController _notesController;

  late DebtType _type;
  DateTime? _dueDate;
  late bool _isPaid;

  bool get _isEditMode => widget.debt != null;

  @override
  void initState() {
    super.initState();
    final d = widget.debt;

    _titleController = TextEditingController(text: d?.title ?? '');
    _amountController = TextEditingController(text: d?.amount.toString() ?? '');
    _personController = TextEditingController(text: d?.person ?? '');
    _notesController = TextEditingController(text: d?.notes ?? '');

    _type = d?.type ?? DebtType.debt;
    _dueDate = d?.dueDate;
    _isPaid = d?.isPaid ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _personController.dispose();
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
          title: Text(_isEditMode ? 'Edit Debt Details' : 'New Debt Record'),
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
                    labelText: 'Item / Purpose',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the purpose of this debt';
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
                TextFormField(
                  controller: _personController,
                  decoration: const InputDecoration(
                    labelText: 'Person Name',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a person\'s name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildDatePicker(theme),
                const SizedBox(height: 16),
                if (_isEditMode) _buildStatusCheckbox(theme),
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
                    _isEditMode ? 'Save Changes' : 'Create Debt Record',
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
              label: 'I Owe (Payable)',
              isSelected: _type == DebtType.debt,
              color: const Color(0xFFEF4444),
              onTap: () => setState(() => _type = DebtType.debt),
            ),
          ),
          Expanded(
            child: _TypeButton(
              label: 'Owed Me (Receivable)',
              isSelected: _type == DebtType.receivable,
              color: const Color(0xFF10B981),
              onTap: () => setState(() => _type = DebtType.receivable),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(ThemeData theme) {
    final hasDueDate = _dueDate != null;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: hasDueDate ? _pickDate : null,
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Due Date',
                prefixIcon: Icon(Icons.calendar_month_rounded),
              ),
              child: Text(
                hasDueDate ? formatDate(_dueDate!) : 'No Due Date Set',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: hasDueDate ? null : Colors.grey[600],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Switch(
          value: hasDueDate,
          onChanged: (val) {
            setState(() {
              if (val) {
                _dueDate = DateTime.now().add(const Duration(days: 7));
              } else {
                _dueDate = null;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildStatusCheckbox(ThemeData theme) {
    return CheckboxListTile(
      value: _isPaid,
      onChanged: (val) {
        if (val != null) {
          setState(() => _isPaid = val);
        }
      },
      title: const Text('Mark this debt as fully settled/paid'),
      subtitle: const Text('Settled items do not affect active totals'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: EdgeInsets.zero,
      activeColor: theme.colorScheme.primary,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _saveForm(TrackerController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text;
    final amount = double.parse(_amountController.text);
    final person = _personController.text;
    final notes = _notesController.text;

    try {
      if (_isEditMode) {
        await controller.updateDebt(
          original: widget.debt!,
          title: title,
          amount: amount,
          person: person,
          type: _type,
          dueDate: _dueDate,
          notes: notes,
          isPaid: _isPaid,
        );
      } else {
        await controller.addDebt(
          title: title,
          amount: amount,
          person: person,
          type: _type,
          dueDate: _dueDate,
          notes: notes,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving debt record: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, TrackerController controller) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Debt Record?'),
        content: const Text('Are you sure you want to permanently delete this debt record?'),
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
      await controller.deleteDebt(widget.debt!.id!);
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
