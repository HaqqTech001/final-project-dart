import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:daily_mood_journal/db/database_helper.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> with AutomaticKeepAliveClientMixin {
  final List<String> _emojis = ['😃', '🙂', '😐', '☹️', '😢'];
  List<int> _counts = [0, 0, 0, 0, 0];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    setState(() => _loading = true);
    final today = DateTime.now();
    final start = today.subtract(const Duration(days: 6));
    final startKey = DateFormat('yyyy-MM-dd').format(start);
    final endKey = DateFormat('yyyy-MM-dd').format(today);

    final entries = await DatabaseHelper.instance.getEntriesBetween(startKey, endKey);
    final counts = List<int>.filled(5, 0);
    for (final e in entries) {
      if (e.mood >= 0 && e.mood < counts.length) {
        counts[e.mood]++;
      }
    }
    setState(() {
      _counts = counts;
      _loading = false;
    });
  }

  List<BarChartGroupData> _buildBarData() {
    return List.generate(_counts.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: _counts[i].toDouble(),
            width: 22,
            borderRadius: BorderRadius.circular(6),
            color: _barColor(i),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 7,
              color: const Color(0xFFF0F4FF),
            ),
          ),
        ],
      );
    });
  }

  Color _barColor(int index) {
    const palette = [
      Color(0xFFBCE6D8), // greenish
      Color(0xFFFFF1C7), // light yellow
      Color(0xFFE6E6E6), // neutral gray
      Color(0xFFFFD6D6), // light coral
      Color(0xFFDADCF7), // light purple/blue
    ];
    return palette[index % palette.length];
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: _loadCounts,
      child: _loading
          ? ListView(children: const [SizedBox(height: 200), Center(child: CircularProgressIndicator())])
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 90),
              children: [
                const Text('Past 7 days', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1.7,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: (_counts.reduce((a, b) => a > b ? a : b)).toDouble().clamp(1, double.infinity) + 1,
                              barTouchData: BarTouchData(enabled: true),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= _emojis.length) return const Text('');
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                          _emojis[idx],
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                                ),
                                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: FlGridData(show: true, drawHorizontalLine: true, getDrawingHorizontalLine: (_) {
                                return const FlLine(color: Color(0xFFECEEF9), strokeWidth: 1);
                              }),
                              borderData: FlBorderData(show: false),
                              barGroups: _buildBarData(),
                            ),
                            swapAnimationDuration: const Duration(milliseconds: 500),
                            swapAnimationCurve: Curves.easeInOut,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(_emojis.length, (i) {
                            return Column(
                              children: [
                                Text(_emojis[i], style: const TextStyle(fontSize: 18)),
                                const SizedBox(height: 6),
                                Text('${_counts[i]}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            );
                          }),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Tip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        SizedBox(height: 8),
                        Text('Look for patterns. If certain moods repeat frequently, consider journaling more about triggers or seeking support.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
