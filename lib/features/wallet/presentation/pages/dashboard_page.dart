import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/providers.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final now = DateTime.now().toUtc();
    final txAsync = ref.watch(transactionsByMonthProvider((year: now.year, month: now.month)));
    final monthLabel = DateFormat.yMMMM().format(DateTime.now());
    final moneyFmt = NumberFormat.currency(symbol: '₹');

    final toast = GoRouterState.of(context).uri.queryParameters['toast'];
    if (toast == 'tx_saved') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved. Reflected on Home.')));
        context.go('/');
      });
    }
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Dashboard', style: TextStyle(color: Colors.white70)),
                              Text(monthLabel, style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white),
                          onPressed: () => context.go('/profile'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    summaryAsync.when(
                      loading: () => const SizedBox(height: 40, child: Align(alignment: Alignment.centerLeft, child: CircularProgressIndicator(color: Colors.white)) ),
                      error: (e, st) => Text('Error: $e', style: const TextStyle(color: Colors.white)),
                      data: (s) => Text(
                        moneyFmt.format(s.balance),
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Total balance', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: summaryAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (e, st) => const SizedBox.shrink(),
                data: (s) => Row(
                  children: [
                    Expanded(child: _StatCard(label: 'Income', value: moneyFmt.format(s.income), color: const Color(0xFF2ECC71), icon: Icons.trending_up)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'Expense', value: moneyFmt.format(s.expense), color: const Color(0xFFF39C12), icon: Icons.trending_down)),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Statistic Overview', style: Theme.of(context).textTheme.titleMedium)),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.calendar_month, size: 18),
                        label: const Text('Monthly'),
                        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _WeeklyBarChart(),
                ],
              ),
            ),
          ),
          // Category Donut Chart (last 7 days)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Category Chart', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _CategoryDonutChart(
                    onSectionTap: ({required label, required value}) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$label: ₹${value.toStringAsFixed(0)}')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Recent Expenses
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text('Recent Expenses', style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          txAsync.when(
            loading: () => const SliverToBoxAdapter(child: SizedBox(height: 8)),
            error: (e, st) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            data: (txs) {
              final recent = txs.take(2).toList();
              if (recent.isEmpty) return const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.symmetric(horizontal:16, vertical: 8), child: Text('No recent transactions')));
              final moneyFmtSmall = NumberFormat.currency(symbol: '₹');
              return SliverList(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final t = recent[i];
                  final isCredit = t.type.name == 'credit';
                  final color = isCredit ? Colors.green : Colors.red;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.payments, color: Color(0xFF0B5F44)),
                    ),
                    title: Text(t.narration, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: Text(
                      (isCredit ? '+' : '-') + moneyFmtSmall.format(t.amount),
                      style: TextStyle(color: color, fontWeight: FontWeight.w700),
                    ),
                  );
                }, childCount: recent.length),
              );
            },
          ),
          // Promo banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFFFFF59D), Color(0xFFFFF176)]),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('30% OFF', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                            SizedBox(height: 4),
                            Text('Black Friday deal', style: TextStyle(fontWeight: FontWeight.w600)),
                            SizedBox(height: 6),
                            Text('Get discount for every topup, transfer and payment'),
                          ],
                        ),
                      ),
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(color: Color(0xFF0B5F44), borderRadius: BorderRadius.circular(12)),
                        child: const Center(
                          child: Text('30%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Categories header
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: Text('Categories', style: Theme.of(context).textTheme.titleMedium)),
                  TextButton(onPressed: () => context.go('/categories'), child: const Text('View all')),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Error: $e'),
              ),
              data: (categories) {
                if (categories.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No categories yet'),
                  );
                }

                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                  ),
                  itemCount: categories.length.clamp(0, 4),
                  itemBuilder: (context, index) {
                    final c = categories[index];
                    IconData iconFor(String name) {
                      final k = name.toLowerCase();
                      if (k.contains('food')) return Icons.restaurant_menu;
                      if (k.contains('bill') || k.contains('eb')) return Icons.receipt_long;
                      if (k.contains('shop')) return Icons.shopping_bag;
                      if (k.contains('entertain')) return Icons.local_activity;
                      if (k.contains('health')) return Icons.health_and_safety;
                      if (k.contains('transport') || k.contains('bus') || k.contains('cab')) return Icons.directions_bus;
                      if (k.contains('coffee')) return Icons.coffee;
                      return Icons.category;
                    }
                    Color badgeColor(String name) {
                      final k = name.toLowerCase();
                      if (k.contains('food')) return const Color(0xFFFDEBD0);
                      if (k.contains('bill') || k.contains('eb')) return const Color(0xFFD6EAF8);
                      if (k.contains('shop')) return const Color(0xFFE8DAEF);
                      if (k.contains('entertain')) return const Color(0xFFFDEBD0);
                      if (k.contains('health')) return const Color(0xFFF5B7B1);
                      if (k.contains('transport') || k.contains('bus') || k.contains('cab')) return const Color(0xFFD1F2EB);
                      if (k.contains('coffee')) return const Color(0xFFD7CCC8);
                      return Colors.amber.shade100;
                    }
                    Color iconColor(String name) {
                      final k = name.toLowerCase();
                      if (k.contains('food')) return const Color(0xFF27AE60);
                      if (k.contains('bill') || k.contains('eb')) return const Color(0xFF2980B9);
                      if (k.contains('shop')) return const Color(0xFF8E44AD);
                      if (k.contains('entertain')) return const Color(0xFFF39C12);
                      if (k.contains('health')) return const Color(0xFFE74C3C);
                      if (k.contains('transport') || k.contains('bus') || k.contains('cab')) return const Color(0xFF16A085);
                      if (k.contains('coffee')) return const Color(0xFF6D4C41);
                      return Colors.orange;
                    }
                    return Card(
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
                                color: badgeColor(c.name),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(iconFor(c.name), color: iconColor(c.name)),
                            ),
                            const SizedBox(height: 12),
                            Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(DateFormat('MMM dd, yyyy').format(c.lastModifiedUtc.toLocal()),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                            const Spacer(),
                            Text(NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(c.monthlyBudget ?? 0),
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarChart extends ConsumerWidget {
  const _WeeklyBarChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now().toUtc();
    final txAsync = ref.watch(transactionsByMonthProvider((year: now.year, month: now.month)));
    return SizedBox(
      height: 160,
      child: txAsync.when(
        loading: () => const Center(child: SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (txs) {
          if (txs.isEmpty) return Center(child: Text('No data', style: Theme.of(context).textTheme.bodySmall));
          List<double> income = List.filled(4, 0);
          List<double> expense = List.filled(4, 0);
          for (final t in txs) {
            final day = DateTime.utc(t.dateUtc.year, t.dateUtc.month, t.dateUtc.day);
            final weekIndex = ((day.day - 1) ~/ 7).clamp(0, 3);
            if (t.type.name == 'credit') {
              income[weekIndex] += t.amount;
            } else {
              expense[weekIndex] += t.amount;
            }
          }
          final groups = <BarChartGroupData>[];
          for (int i = 0; i < 4; i++) {
            groups.add(BarChartGroupData(x: i, barsSpace: 6, barRods: [
              BarChartRodData(toY: income[i], width: 10, color: const Color(0xFF2ECC71), borderRadius: BorderRadius.circular(4)),
              BarChartRodData(toY: expense[i], width: 10, color: const Color(0xFFF39C12), borderRadius: BorderRadius.circular(4)),
            ]));
          }
          return BarChart(BarChartData(
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('W${(value.toInt() + 1)}', style: Theme.of(context).textTheme.labelSmall),
                  ),
                ),
              ),
            ),
            barGroups: groups,
          ));
        },
      ),
    );
  }
}

class _CategoryDonutChart extends ConsumerWidget {
  const _CategoryDonutChart({this.onSectionTap});
  final void Function({required String label, required double value})? onSectionTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now().toUtc();
    final txAsync = ref.watch(transactionsByMonthProvider((year: now.year, month: now.month)));
    final catMapAsync = ref.watch(categoriesMapProvider);
    return SizedBox(
      height: 180,
      child: txAsync.when(
        loading: () => const Center(child: SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (txs) {
          if (txs.isEmpty) return Center(child: Text('No data', style: Theme.of(context).textTheme.bodySmall));
          // last 7 days only
          final cutoff = now.subtract(const Duration(days: 7));
          final recent = txs.where((t) => t.dateUtc.isAfter(cutoff)).toList();
          final expenses = recent.where((t) => t.type.name != 'credit').toList();
          if (expenses.isEmpty) return Center(child: Text('No expenses', style: Theme.of(context).textTheme.bodySmall));
          final catMap = catMapAsync.maybeWhen(data: (m) => m, orElse: () => <String, dynamic>{});
          final Map<String, double> byCat = {};
          for (final t in expenses) {
            final name = t.categoryId != null ? (catMap[t.categoryId!]?.name ?? 'Others') : 'Others';
            byCat.update(name, (v) => v + t.amount, ifAbsent: () => t.amount);
          }
          final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final top = entries.take(3).toList();
          final restSum = entries.skip(3).fold<double>(0, (p, e) => p + e.value);
          if (restSum > 0) top.add(MapEntry('Others', restSum));
          // Distinct palette per known labels
          Color colorFor(String label) {
            final key = label.trim().toLowerCase();
            switch (key) {
              case 'food':
                return const Color(0xFF27AE60);
              case 'bills':
              case 'eb':
                return const Color(0xFF2980B9);
              case 'shopping':
                return const Color(0xFF8E44AD);
              case 'entertainment':
                return const Color(0xFFF39C12);
              case 'health':
                return const Color(0xFFE74C3C);
              case 'transport':
                return const Color(0xFF16A085);
              case 'coffee':
                return const Color(0xFF6D4C41);
              default:
                return const Color(0xFF34495E);
            }
          }
          final total = top.fold<double>(0, (p, e) => p + e.value);
          final sections = <PieChartSectionData>[];
          for (int i = 0; i < top.length; i++) {
            final e = top[i];
            final pct = total == 0 ? 0 : (e.value / total * 100);
            sections.add(PieChartSectionData(
              color: colorFor(e.key),
              value: e.value,
              title: '${pct.toStringAsFixed(0)}%',
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
              radius: 48,
            ));
          }
          return Column(
            children: [
              SizedBox(
                height: 140,
                child: PieChart(PieChartData(
                  sections: sections,
                  centerSpaceRadius: 38,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(
                    touchCallback: (evt, resp) {
                      final idx = resp?.touchedSection?.touchedSectionIndex;
                      if (idx != null && idx >= 0 && idx < top.length) {
                        final entry = top[idx];
                        onSectionTap?.call(label: entry.key, value: entry.value);
                      }
                    },
                  ),
                )),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < top.length; i++)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: colorFor(top[i].key), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(top[i].key),
                    ]),
                ],
              )
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
