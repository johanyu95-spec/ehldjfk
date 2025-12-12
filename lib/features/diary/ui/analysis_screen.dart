import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../data/diary_entry.dart';
import '../data/diary_service.dart';

class AnalysisScreen extends StatelessWidget {
  final DiaryService diaryService;

  const AnalysisScreen({super.key, required this.diaryService});

  @override
  Widget build(BuildContext context) {
    final entries =
        diaryService.getAllEntries().reversed.toList(); // Oldest first

    // Cap at last 7 entries for simplicity
    final recentEntries =
        entries.length > 7 ? entries.sublist(entries.length - 7) : entries;

    return Scaffold(
      appBar: AppBar(title: const Text("감정 흐름")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text("주간 기분 차트",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            AspectRatio(
              aspectRatio: 1.5,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 30),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 &&
                              value.toInt() < recentEntries.length) {
                            return Text(
                              DateFormat.E()
                                  .format(recentEntries[value.toInt()].date),
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: Colors.grey.withOpacity(0.3))),
                  minX: 0,
                  maxX: (recentEntries.length - 1).toDouble(),
                  minY: 0,
                  maxY: 1.0,
                  lineBarsData: [
                    LineChartBarData(
                      spots: recentEntries.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value.emotionScore);
                      }).toList(),
                      isCurved: true,
                      color: AppColors.matchaGreen,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.matchaGreen.withOpacity(0.2)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
