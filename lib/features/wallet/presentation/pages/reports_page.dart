import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: const [Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: _TopNav(current: 'reports'))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('September 2025', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                IconButton(onPressed: () {}, icon: const Icon(Icons.chevron_left)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.chevron_right)),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(value: 40, color: Colors.blue, title: 'Food'),
                        PieChartSectionData(value: 25, color: Colors.green, title: 'Transport'),
                        PieChartSectionData(value: 15, color: Colors.orange, title: 'Bills'),
                        PieChartSectionData(value: 20, color: Colors.purple, title: 'Other'),
                      ],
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
}

class _TopNav extends StatelessWidget {
  final String current; // 'dashboard' | 'reports'
  const _TopNav({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'dashboard', label: Text('Dashboard')),
            ButtonSegment(value: 'reports', label: Text('Reports')),
          ],
          selected: {current},
          onSelectionChanged: (sel) {
            final value = sel.first;
            if (value == 'dashboard') context.go('/');
            if (value == 'reports') context.go('/reports');
          },
        ),
      ],
    );
  }
}
