import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  List<MonthChart>? _months;
  String? _error;
  MonthChart? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final months = await Api.fetchCharts();
      if (mounted) {
        setState(() {
          _months = months;
          _selected = months.isNotEmpty ? months.first : null;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_months == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final m = _selected!;
    final games = m.gameNames;
    final gold = const Color(0xFFD4AF37);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Text('📊 Monthly Chart',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              DropdownButton<MonthChart>(
                value: m,
                dropdownColor: const Color(0xFF16233B),
                items: _months!
                    .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.label,
                            style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) => setState(() => _selected = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              child: DataTable(
                headingRowHeight: 44,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 40,
                columnSpacing: 18,
                headingRowColor:
                    WidgetStatePropertyAll(gold.withValues(alpha: .12)),
                border: TableBorder.all(color: Colors.white12, width: .6),
                columns: [
                  const DataColumn(
                      label: Text('DATE',
                          style: TextStyle(fontWeight: FontWeight.w800))),
                  ...games.map((g) => DataColumn(
                      label: Text(g,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              color: gold)))),
                ],
                rows: m.sortedDates.map((date) {
                  final day = m.chart[date] ?? {};
                  return DataRow(cells: [
                    DataCell(Text(date,
                        style:
                            const TextStyle(fontWeight: FontWeight.w700))),
                    ...games.map((g) {
                      final v = day[g] ?? '-';
                      final declared =
                          v != 'XX' && v != '-' && v.trim().isNotEmpty;
                      return DataCell(Text(
                        declared ? v : '—',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: declared
                              ? const Color(0xFF4ADE80)
                              : Colors.white30,
                        ),
                      ));
                    }),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
