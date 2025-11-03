import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_lite/core/di/providers.dart' as core_providers;
import 'package:habit_tracker_lite/features/wallet/presentation/providers.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(core_providers.walletRepositoryProvider);
    final moneyFmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Builder(builder: (context) {
        final categoriesAsync = ref.watch(categoriesStreamProvider);
        return categoriesAsync.when(
          loading: () => const Center(child: SizedBox()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (categories) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0B5F44), Color(0xFF0A4E39)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Category', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              SizedBox(height: 4),
                              Text('Manage your spending categories', style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Color(0xFF0B5F44),
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(12),
                          ),
                          onPressed: () => context.go('/categories/add'),
                          child: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (categories.isEmpty)
                const SliverFillRemaining(child: Center(child: Text('No categories')))
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                    ),
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final c = categories[i];
                      return InkWell(
                        onTap: () async {
                          final controller = TextEditingController(text: c.monthlyBudget?.toString() ?? '');
                          final newBudget = await showDialog<double?>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Set monthly budget'),
                              content: TextField(
                                controller: controller,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(prefixText: '₹ '),
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                FilledButton(
                                  onPressed: () {
                                    final v = double.tryParse(controller.text);
                                    Navigator.pop(ctx, v);
                                  },
                                  child: const Text('Save'),
                                ),
                              ],
                            ),
                          );
                          if (newBudget != null) {
                            repo.upsertCategory(c.copyWith(monthlyBudget: newBudget));
                          }
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 36,
                                  width: 36,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFDF3D7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.category, color: Color(0xFF0B5F44)),
                                ),
                                const SizedBox(height: 12),
                                Text(c.name, style: TextStyle(fontWeight: FontWeight.w600, color: scheme.onSurface)),
                                const SizedBox(height: 2),
                                Text(DateFormat('MMM dd, yyyy').format(c.lastModifiedUtc.toLocal()),
                                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                                const Spacer(),
                                Text(moneyFmt.format(c.monthlyBudget ?? 0),
                                    style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600)),
                                Row(
                                  children: [
                                    Text('Alert', style: TextStyle(color: scheme.onSurface)),
                                    const Spacer(),
                                    Switch(
                                      value: c.alertEnabled,
                                      onChanged: (v) => repo.upsertCategory(c.copyWith(alertEnabled: v)),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    }, childCount: categories.length),
                  ),
                ),
            ],
          );
          },
        );
      }),
    );
  }
}
