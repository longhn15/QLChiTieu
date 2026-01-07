import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../notifiers/statistics_notifier.dart';

/// Bar chart widget for monthly income vs expense comparison
class MonthlyBarChart extends StatelessWidget {
  final List<MonthlyComparison> comparison;

  const MonthlyBarChart({super.key, required this.comparison});

  @override
  Widget build(BuildContext context) {
    final maxY = _calculateMaxY();

    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final month = comparison[groupIndex];
                final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
                final value = rodIndex == 0 ? month.income : month.expense;
                final label = rodIndex == 0 ? 'Thu' : 'Chi';
                
                return BarTooltipItem(
                  '$label\n${currencyFormat.format(value)}',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= comparison.length) return const Text('');
                  final month = comparison[value.toInt()];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'T${month.month}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    _formatYAxis(value),
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey[300],
                strokeWidth: 1,
              );
            },
          ),
          barGroups: _buildBarGroups(),
        ),
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    return List.generate(comparison.length, (index) {
      final month = comparison[index];
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: month.income,
            color: Colors.green,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          BarChartRodData(
            toY: month.expense,
            color: Colors.red,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }

  double _calculateMaxY() {
    double max = 0;
    for (final month in comparison) {
      if (month.income > max) max = month.income;
      if (month.expense > max) max = month.expense;
    }
    // Add 20% padding
    return max * 1.2;
  }

  String _formatYAxis(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(0)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
