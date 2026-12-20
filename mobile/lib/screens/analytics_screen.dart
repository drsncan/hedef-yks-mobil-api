import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../services/exam_service.dart';
import '../services/study_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final StudyService _studyService = StudyService();
  final ExamService _examService = ExamService();

  bool _isLoading = true;
  List<dynamic> _studies = [];
  List<dynamic> _exams = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _studyService.getStudies(),
      _examService.getExams(),
    ]);
    if (!mounted) return;
    setState(() {
      _studies = results[0];
      _exams = results[1];
      _isLoading = false;
    });
  }

  DateTime? _parseStudyDate(dynamic item) {
    final raw = item['study_date'] ?? item['created_at'] ?? item['date'];
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString())?.toLocal();
  }

  String _shortDayName(int weekday) {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[(weekday - 1).clamp(0, 6)];
  }

  /// Son 7 günün tarih listesini (eskiden bugüne) döner
  List<DateTime> _lastSevenDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
  }

  /// Son 7 günün günlük toplam soru sayılarını hesaplar
  List<double> _weeklyQuestionTotals(List<DateTime> days) {
    final totals = List<double>.filled(7, 0);
    for (final s in _studies) {
      final dt = _parseStudyDate(s);
      if (dt == null) continue;
      final dOnly = DateTime(dt.year, dt.month, dt.day);
      final qCount = (s['question_count'] as num?)?.toDouble() ?? 0.0;
      for (int i = 0; i < days.length; i++) {
        if (days[i] == dOnly) {
          totals[i] += qCount;
          break;
        }
      }
    }
    return totals;
  }

  /// Belirli sınav türünü (TYT / AYT) tarihe göre eskiden yeniye sıralar
  List<dynamic> _sortedExamsByType(String type) {
    final filtered = _exams.where((e) => e['exam_type'] == type).toList();
    filtered.sort((a, b) {
      final da = DateTime.tryParse((a['exam_date'] ?? '').toString()) ?? DateTime(2000);
      final db = DateTime.tryParse((b['exam_date'] ?? '').toString()) ?? DateTime(2000);
      return da.compareTo(db);
    });
    return filtered;
  }

  String _formatShortDate(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final days = _lastSevenDays();
    final weeklyTotals = _weeklyQuestionTotals(days);
    final totalWeeklyQuestions = weeklyTotals.fold<double>(0, (a, b) => a + b).toInt();

    final tytExams = _sortedExamsByType('TYT');
    final aytExams = _sortedExamsByType('AYT');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performans Grafikleri'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildWeeklyBarChartCard(days, weeklyTotals, totalWeeklyQuestions),
                  const SizedBox(height: 20),
                  _buildExamTrendCard(tytExams, aytExams),
                ],
              ),
            ),
    );
  }

  Widget _buildWeeklyBarChartCard(
    List<DateTime> days,
    List<double> totals,
    int totalWeeklyQuestions,
  ) {
    final maxVal = totals.fold<double>(0, (m, v) => v > m ? v : m);
    final maxY = maxVal == 0 ? 50.0 : (maxVal * 1.25).ceilToDouble();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Haftalık Soru Dağılımı',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                    '$totalWeeklyQuestions Soru',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  backgroundColor: Colors.indigo.shade50,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Son 7 günde günlük çözülen toplam soru sayıları',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final d = days[group.x];
                        return BarTooltipItem(
                          '${d.day}.${d.month}\n${rod.toY.toInt()} soru',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _shortDayName(days[idx].weekday),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: totals[i],
                          width: 18,
                          color: Colors.indigo,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamTrendCard(List<dynamic> tytExams, List<dynamic> aytExams) {
    final tytSpots = List.generate(
      tytExams.length,
      (i) => FlSpot(i.toDouble(), (tytExams[i]['total_net'] as num).toDouble()),
    );
    final aytSpots = List.generate(
      aytExams.length,
      (i) => FlSpot(i.toDouble(), (aytExams[i]['total_net'] as num).toDouble()),
    );

    final hasAnyExam = tytSpots.isNotEmpty || aytSpots.isNotEmpty;
    final referenceExams = tytExams.length >= aytExams.length ? tytExams : aytExams;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TYT / AYT Net Artış Eğrisi',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _buildLegendItem(Colors.blue, 'TYT (${tytExams.length})'),
                const SizedBox(width: 16),
                _buildLegendItem(Colors.orange, 'AYT (${aytExams.length})'),
              ],
            ),
            const SizedBox(height: 20),
            if (!hasAnyExam)
              const SizedBox(
                height: 180,
                child: Center(
                  child: Text('Grafik için Denemeler sekmesinden en az bir deneme ekleyin.'),
                ),
              )
            else
              SizedBox(
                height: 240,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: 120,
                    lineTouchData: LineTouchData(
                      enabled: true,
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final isTyt = spot.barIndex == 0 && tytSpots.isNotEmpty;
                            final list = isTyt ? tytExams : aytExams;
                            final idx = spot.x.toInt();
                            final name = (idx >= 0 && idx < list.length)
                                ? list[idx]['exam_name']
                                : '';
                            return LineTooltipItem(
                              '${isTyt ? "TYT" : "AYT"}: ${spot.y.toStringAsFixed(2)} Net\n$name',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 20,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        left: BorderSide(color: Colors.grey.shade300),
                        bottom: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          interval: 20,
                          getTitlesWidget: (value, meta) => Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= referenceExams.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _formatShortDate(referenceExams[idx]['exam_date']?.toString()),
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      if (tytSpots.isNotEmpty)
                        LineChartBarData(
                          spots: tytSpots,
                          isCurved: true,
                          preventCurveOverShooting: true,
                          color: Colors.blue,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.blue.withOpacity(0.12),
                          ),
                        ),
                      if (aytSpots.isNotEmpty)
                        LineChartBarData(
                          spots: aytSpots,
                          isCurved: true,
                          preventCurveOverShooting: true,
                          color: Colors.orange,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.orange.withOpacity(0.12),
                          ),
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

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}