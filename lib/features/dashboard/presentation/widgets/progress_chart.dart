import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgressChart extends StatelessWidget {
  final List<Map<String, dynamic>> analysisData;

  const ProgressChart({super.key, required this.analysisData});

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < analysisData.length; i++) {
      // Use a reversed index for the x-axis to show the latest session on the right
      spots.add(FlSpot(i.toDouble(), analysisData[analysisData.length - 1 - i]['score'].toDouble()));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: bottomTitleWidgets,
              interval: 1,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: leftTitleWidgets,
              interval: 20,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: const LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
            ),
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [Colors.deepPurple.withOpacity(0.3), Colors.purpleAccent.withOpacity(0.1)],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (spot) => Colors.deepPurple,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final dataIndex = analysisData.length - 1 - spot.spotIndex;
                if (dataIndex < 0 || dataIndex >= analysisData.length) return null;
                final timestamp = analysisData[dataIndex]['timestamp'];
                final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
                return LineTooltipItem(
                  'Score: ${spot.y.toInt()}\nDate: ${date.day}/${date.month}',
                  GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.bold),
                );
              }).where((item) => item != null).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    final index = value.toInt();
    final style = GoogleFonts.roboto(fontSize: 12, color: Colors.grey[700]);
    if (index >= 0 && index < analysisData.length) {
        // Prevents label overlap by showing only some labels
        if (index % 2 == 0) {
            final timestamp = analysisData[analysisData.length - 1 - index]['timestamp'];
            final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
            return Text('${date.day}/${date.month}', style: style);
        }
    }
    return const Text('');
  }

    Widget leftTitleWidgets(double value, TitleMeta meta) {
        final style = GoogleFonts.roboto(fontSize: 12, color: Colors.grey[700]);
        if (value.toInt() % 20 == 0 && value.toInt() <= 100) { // Only show labels for multiples of 20 up to 100
            return Text(value.toInt().toString(), style: style, textAlign: TextAlign.left);
        }
        return const Text('');
    }
}
