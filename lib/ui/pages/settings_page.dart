import 'package:flutter/material.dart';

import '../../app/app_controllers.dart';
import '../../controllers/tracker_controller.dart';
import '../widgets/app_surface_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = AppControllers.of(context).settingsController;
    final trackerController = AppControllers.of(context).trackerController;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: Listenable.merge([settingsController, trackerController]),
      builder: (context, _) {
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            _buildDeveloperCard(context),
            const SizedBox(height: 20),
            _buildSectionHeader(context, 'Preferences'),
            const SizedBox(height: 10),
            AppSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    value: settingsController.isDarkMode,
                    onChanged: settingsController.updateTheme,
                    title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Toggle between dark and light themes'),
                    secondary: Icon(
                      settingsController.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.currency_exchange_rounded, color: theme.colorScheme.primary),
                    title: const Text('Currency Symbol', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Choose default currency for display'),
                    trailing: DropdownButton<String>(
                      value: settingsController.currency,
                      underline: const SizedBox(),
                      onChanged: (val) {
                        if (val != null) {
                          settingsController.updateCurrency(val);
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: 'TRY', child: Text('₺ (TRY)')),
                        DropdownMenuItem(value: 'USD', child: Text('\$ (USD)')),
                        DropdownMenuItem(value: 'EUR', child: Text('€ (EUR)')),
                        DropdownMenuItem(value: 'GBP', child: Text('£ (GBP)')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader(context, 'Database Operations'),
            const SizedBox(height: 10),
            AppSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded, color: Color(0xFF3B82F6)),
                    title: const Text('Load Demo Data', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Populate database with sample items for testing'),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    onTap: () => _seedData(context, trackerController),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_rounded, color: Color(0xFFEF4444)),
                    title: const Text('Reset Database', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Delete all transactions and active debt logs'),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                    ),
                    onTap: () => _confirmReset(context, trackerController),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Expense & Debt Tracker v1.0.0',
                style: theme.textTheme.labelMedium?.copyWith(color: Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildDeveloperCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
            child: Text(
              'ET',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emirhan Toğuç',
                  style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Student ID: 22040102020',
                  style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'CEN306 - Mobile App Development',
                  style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _seedData(BuildContext context, TrackerController controller) async {
    await controller.seedDemoData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database populated with demo transactions & debts!')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, TrackerController controller) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text('This will delete all records. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local records cleared successfully.')),
        );
      }
    }
  }
}
