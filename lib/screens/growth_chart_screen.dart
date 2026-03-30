import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/record_provider.dart';
import '../models/record_model.dart';

class GrowthChartScreen extends StatefulWidget {
  const GrowthChartScreen({super.key});

  @override
  State<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends State<GrowthChartScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('成長グラフ'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '身長'),
            Tab(text: '体重'),
          ],
        ),
      ),
      body: Consumer<RecordProvider>(
        builder: (context, provider, child) {
          final growthRecords = provider.records
              .where((r) => r.type == RecordType.growth && r.metadata != null)
              .toList()
            ..sort((a, b) => a.recordDate.compareTo(b.recordDate));

          if (growthRecords.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.show_chart,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '身長・体重の記録がありません',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '記録画面から身長・体重を記録しましょう',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4),
                        ),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildHeightChart(context, growthRecords),
              _buildWeightChart(context, growthRecords),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeightChart(BuildContext context, List<RecordModel> records) {
    final heightData = records
        .where((r) => r.metadata?['height'] != null)
        .map((r) => _GrowthData(
              date: r.recordDate,
              value: (r.metadata!['height'] as num).toDouble(),
            ))
        .toList();

    if (heightData.isEmpty) {
      return const Center(child: Text('身長の記録がありません'));
    }

    return _buildChart(
      context,
      heightData,
      '身長 (cm)',
      Colors.blue,
    );
  }

  Widget _buildWeightChart(BuildContext context, List<RecordModel> records) {
    final weightData = records
        .where((r) => r.metadata?['weight'] != null)
        .map((r) => _GrowthData(
              date: r.recordDate,
              value: (r.metadata!['weight'] as num).toDouble(),
            ))
        .toList();

    if (weightData.isEmpty) {
      return const Center(child: Text('体重の記録がありません'));
    }

    return _buildChart(
      context,
      weightData,
      '体重 (kg)',
      Colors.green,
    );
  }

  Widget _buildChart(
    BuildContext context,
    List<_GrowthData> data,
    String label,
    Color color,
  ) {
    final minValue = data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    final maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    // Ensure there's a range even if all values are the same
    final range = maxValue - minValue;
    final padding = range > 0 ? range * 0.1 : minValue * 0.1;
    final effectiveMin = minValue - padding;
    final effectiveMax = maxValue + padding;
    final effectiveRange = effectiveMax - effectiveMin;
    // Ensure interval is never 0 or negative
    final horizontalInterval = effectiveRange > 0 ? effectiveRange / 5 : 1.0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Summary cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  context,
                  '最新',
                  '${data.last.value}',
                  label.contains('身長') ? 'cm' : 'kg',
                  color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  context,
                  '記録数',
                  '${data.length}',
                  '回',
                  Colors.grey,
                ),
              ),
              if (data.length >= 2) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    '変化',
                    '+${(data.last.value - data.first.value).toStringAsFixed(1)}',
                    label.contains('身長') ? 'cm' : 'kg',
                    Colors.orange,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          // Chart
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: horizontalInterval,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: data.length > 6 ? (data.length / 4).ceil().toDouble() : 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            DateFormat('M/d').format(data[index].date),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minY: effectiveMin,
                maxY: effectiveMax,
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.value);
                    }).toList(),
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: color,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final record = data[index];
                        return LineTooltipItem(
                          '${DateFormat('yyyy/M/d').format(record.date)}\n${record.value}${label.contains('身長') ? 'cm' : 'kg'}',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Data list
          Text(
            '記録一覧',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[data.length - 1 - index];
                return Card(
                  margin: const EdgeInsets.only(right: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('M/d').format(item.date),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.value}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String label,
    String value,
    String unit,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(width: 2),
                Text(
                  unit,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GrowthData {
  final DateTime date;
  final double value;

  _GrowthData({required this.date, required this.value});
}
