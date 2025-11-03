import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/providers.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class TransactionsListPage extends ConsumerStatefulWidget {
  const TransactionsListPage({super.key});

  @override
  ConsumerState<TransactionsListPage> createState() => _TransactionsListPageState();
}

class _TransactionsListPageState extends ConsumerState<TransactionsListPage> {
  final _searchCtrl = TextEditingController();
  String _type = 'all'; // all | debit | credit
  String? _categoryId; // null => all
  DateTime? _from;
  DateTime? _to;
  double? _minAmount;
  double? _maxAmount;
  String _sort = 'date'; // date | amount
  bool _asc = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final txStream = ref.watch(transactionsByMonthProvider((year: now.year, month: now.month)));
    final dateFmt = DateFormat.yMMMd().add_jm();
    final moneyFmt = NumberFormat.currency(symbol: '₹');
    final monthLabel = DateFormat.yMMMM().format(DateTime.now());
    final categoriesMapAsync = ref.watch(categoriesMapProvider);

    return Scaffold(
      body: CustomScrollView(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Transaction', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    Text(monthLabel, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search',
                        fillColor: Colors.white,
                        filled: true,
                        prefixIcon: const Icon(Icons.search),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Semantics(
                        button: true,
                        label: 'Filter type. Current: $_type',
                        child: InputChip(
                          avatar: Icon(
                            _type == 'credit' ? Icons.trending_up : _type == 'debit' ? Icons.trending_down : Icons.all_inclusive,
                            color: const Color(0xFF0B5F44),
                          ),
                          label: Text(_type == 'all' ? 'All' : (_type == 'credit' ? 'Income' : 'Expense')),
                          onPressed: () {
                            setState(() {
                              _type = _type == 'all' ? 'debit' : _type == 'debit' ? 'credit' : 'all';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Open filters panel',
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.filter_list),
                          label: const Text('Filters'),
                          onPressed: () => _openFiltersSheet(context, categoriesMapAsync),
                        ),
                      ),
                      const Spacer(),
                      Semantics(
                        button: true,
                        label: 'Sort',
                        child: IconButton(
                          tooltip: 'Sort',
                          icon: Icon(_sort == 'date' ? Icons.calendar_today : Icons.attach_money),
                          onPressed: () {
                            setState(() {
                              if (_sort == 'date') {
                                _sort = 'amount';
                              } else {
                                _sort = 'date';
                              }
                            });
                          },
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: _asc ? 'Ascending' : 'Descending',
                        child: IconButton(
                          tooltip: _asc ? 'Ascending' : 'Descending',
                          icon: Icon(_asc ? Icons.arrow_upward : Icons.arrow_downward),
                          onPressed: () => setState(() => _asc = !_asc),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
          txStream.when(
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            error: (e, _) => SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            data: (txs) {
              final q = _searchCtrl.text.trim().toLowerCase();
              var filtered = q.isEmpty ? txs : txs.where((t) => t.narration.toLowerCase().contains(q)).toList();
              // type
              if (_type != 'all') {
                filtered = filtered.where((t) => t.type.name == _type).toList();
              }
              // category
              if (_categoryId != null) {
                filtered = filtered.where((t) => t.categoryId == _categoryId).toList();
              }
              // date range
              if (_from != null) {
                filtered = filtered.where((t) => !t.dateUtc.isBefore(_from!)).toList();
              }
              if (_to != null) {
                filtered = filtered.where((t) => !t.dateUtc.isAfter(_to!)).toList();
              }
              // amount range
              if (_minAmount != null) {
                filtered = filtered.where((t) => t.amount >= _minAmount!).toList();
              }
              if (_maxAmount != null) {
                filtered = filtered.where((t) => t.amount <= _maxAmount!).toList();
              }
              // sort
              filtered.sort((a, b) {
                int cmp;
                if (_sort == 'amount') {
                  cmp = a.amount.compareTo(b.amount);
                } else {
                  cmp = a.dateUtc.compareTo(b.dateUtc);
                }
                return _asc ? cmp : -cmp;
              });
              if (filtered.isEmpty) {
                return const SliverFillRemaining(child: Center(child: Text('No transactions')));
              }
              return SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final t = filtered[i];
                  final isCredit = t.type.name == 'credit';
                  final sign = isCredit ? '+' : '-';
                  final color = isCredit ? Colors.green : Colors.red;
                  final catName = categoriesMapAsync.maybeWhen(
                    data: (map) => (t.categoryId != null) ? (map[t.categoryId!]?.name ?? 'Others') : 'Others',
                    orElse: () => '—',
                  );
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.payments, color: Color(0xFF0B5F44)),
                    ),
                    title: Text(t.narration, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Row(
                      children: [
                        Text(dateFmt.format(t.dateUtc.toLocal())),
                        const SizedBox(width: 8),
                        const Text('•'),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(999)),
                          child: Text(catName, style: const TextStyle(color: Color(0xFF0B5F44))),
                        ),
                      ],
                    ),
                    trailing: Text(
                      '$sign${moneyFmt.format(t.amount)}',
                      style: TextStyle(color: color, fontWeight: FontWeight.w700),
                    ),
                    onTap: () => context.push('/tx/${t.id}'),
                  );
                },
              );
            },
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: const Color(0xFF0B5F44).withValues(alpha: 0.4), blurRadius: 16, spreadRadius: 2),
          ],
        ),
        child: FloatingActionButton(
          heroTag: 'fab_add_tx',
          onPressed: () => context.go('/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _openFiltersSheet(BuildContext context, AsyncValue<Map<String, dynamic>> categoriesMapAsync) async {
    final minCtrl = TextEditingController(text: _minAmount?.toString() ?? '');
    final maxCtrl = TextEditingController(text: _maxAmount?.toString() ?? '');
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final cats = categoriesMapAsync.maybeWhen(data: (m) => m, orElse: () => <String, dynamic>{});
        return Padding(
          padding: EdgeInsets.only(left:16,right:16,bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, top: 12),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children:[const Icon(Icons.filter_list), const SizedBox(width:8), const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700))]),
              const SizedBox(height: 12),
              const Text('Type'),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'all', label: Text('All'), icon: Icon(Icons.all_inclusive)),
                  ButtonSegment(value: 'debit', label: Text('Expense'), icon: Icon(Icons.trending_down)),
                  ButtonSegment(value: 'credit', label: Text('Income'), icon: Icon(Icons.trending_up)),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() => _type = v.first),
              ),
              const SizedBox(height: 12),
              const Text('Category'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _categoryId,
                items: [
                  const DropdownMenuItem<String>(value: null, child: Text('All')),
                  ...cats.entries.map((e) => DropdownMenuItem<String>(value: e.key, child: Text(e.value.name)))
                ],
                onChanged: (v) => setState(() => _categoryId = v),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.category), border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text('Date range'),
              const SizedBox(height: 6),
              Row(children:[
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.date_range),
                  label: Text(_from == null ? 'From' : DateFormat.yMMMd().format(_from!.toLocal())),
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(context: ctx, firstDate: DateTime(now.year-3), lastDate: DateTime(now.year+1), initialDate: _from?.toLocal() ?? now);
                    if (picked != null) setState(() => _from = DateTime.utc(picked.year, picked.month, picked.day));
                  },
                )),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.event_available),
                  label: Text(_to == null ? 'To' : DateFormat.yMMMd().format(_to!.toLocal())),
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(context: ctx, firstDate: DateTime(now.year-3), lastDate: DateTime(now.year+1), initialDate: _to?.toLocal() ?? now);
                    if (picked != null) setState(() => _to = DateTime.utc(picked.year, picked.month, picked.day, 23,59,59));
                  },
                )),
              ]),
              const SizedBox(height: 12),
              const Text('Amount range'),
              const SizedBox(height: 6),
              Row(children:[
                Expanded(child: TextField(controller: minCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Min', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: maxCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Max', border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 12),
              const Text('Sort'),
              const SizedBox(height: 6),
              Row(children:[
                Expanded(child: DropdownButtonFormField<String>(
                  value: _sort,
                  items: const [
                    DropdownMenuItem(value: 'date', child: Text('Date')),
                    DropdownMenuItem(value: 'amount', child: Text('Amount')),
                  ],
                  onChanged: (v) => setState(() => _sort = v ?? 'date'),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.sort), border: OutlineInputBorder()),
                )),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: _asc ? 'Ascending' : 'Descending',
                  icon: Icon(_asc ? Icons.arrow_upward : Icons.arrow_downward),
                  onPressed: () => setState(() => _asc = !_asc),
                )
              ]),
              const SizedBox(height: 16),
              Row(children:[
                OutlinedButton.icon(onPressed: (){ setState((){ _type='all'; _categoryId=null; _from=null; _to=null; _minAmount=null; _maxAmount=null; _sort='date'; _asc=false; }); Navigator.pop(ctx); }, icon: const Icon(Icons.refresh), label: const Text('Reset')),
                const Spacer(),
                FilledButton.icon(onPressed: (){ setState((){ _minAmount = double.tryParse(minCtrl.text.trim()); _maxAmount = double.tryParse(maxCtrl.text.trim()); }); Navigator.pop(ctx); }, icon: const Icon(Icons.check), label: const Text('Apply')),
              ])
            ]),
          ),
        );
      },
    );
  }
}
