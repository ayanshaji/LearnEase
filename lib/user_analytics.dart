import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class UserAnalyticsScreen extends StatefulWidget {
  const UserAnalyticsScreen({super.key});

  @override
  State<UserAnalyticsScreen> createState() => _UserAnalyticsScreenState();
}

class _UserAnalyticsScreenState extends State<UserAnalyticsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  String? error;

  // last N days data
  final int days = 7;
  late List<DateTime> _dateAxis; // day start
  late List<int> _counts; // login counts per day

  @override
  void initState() {
    super.initState();
    _dateAxis = List.generate(days, (i) {
      final d = DateTime.now().subtract(Duration(days: (days - 1 - i)));
      return DateTime(d.year, d.month, d.day); // start of day
    });
    _counts = List.filled(days, 0);
    _loadLoginCounts();
  }

  Future<void> _loadLoginCounts() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      // fetch last N days (UTC-ish); good enough for analytics display
      final from = DateTime.now().subtract(Duration(days: days - 1));
      final fromIso = DateTime(from.year, from.month, from.day).toIso8601String();

      final rows = await supabase
          .from('user_logins')
          .select('logged_in_at')
          .gte('logged_in_at', fromIso);

      // bucket counts by local day (simple)
      final Map<String, int> byDay = {};

      for (final r in rows as List) {
        final tsRaw = r['logged_in_at']?.toString();
        if (tsRaw == null) continue;
        final dt = DateTime.tryParse(tsRaw);
        if (dt == null) continue;

        final key = "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
        byDay[key] = (byDay[key] ?? 0) + 1;
      }

      final newCounts = <int>[];
      for (final day in _dateAxis) {
        final key = "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";
        newCounts.add(byDay[key] ?? 0);
      }

      setState(() {
        _counts = newCounts;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  String _dayLabel(DateTime d) {
    // short label: 12 Feb
    const months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
    return "${d.day} ${months[d.month - 1]}";
  }

  @override
  Widget build(BuildContext context) {
    final total = _counts.fold<int>(0, (a, b) => a + b);
    final maxY = (_counts.isEmpty ? 1 : (_counts.reduce((a, b) => a > b ? a : b)));
    final chartMaxY = (maxY <= 2) ? 3.0 : (maxY * 1.3);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1113),
      appBar: AppBar(
        title: const Text(
          "User Analytics",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF14171A),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _loadLoginCounts,
            icon: const Icon(Icons.refresh, color: Colors.white70),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : (error != null)
                ? Center(
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.10)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.people_alt_outlined, color: Colors.white70),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Logins (last 7 days)",
                                    style: TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "$total total",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        "Daily logins",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),

                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.08)),
                          ),
                          child: LineChart(
                            LineChartData(
                              minX: 0,
                              maxX: (days - 1).toDouble(),
                              minY: 0,
                              maxY: chartMaxY,
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                horizontalInterval: 1,
                                getDrawingHorizontalLine: (value) => FlLine(
                                  color: Colors.white.withOpacity(0.08),
                                  strokeWidth: 1,
                                ),
                              ),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 32,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i < 0 || i >= _dateAxis.length) return const SizedBox.shrink();
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          _dayLabel(_dateAxis[i]),
                                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: List.generate(days, (i) {
                                    return FlSpot(i.toDouble(), _counts[i].toDouble());
                                  }),
                                  isCurved: true,
                                  barWidth: 3,
                                  dotData: FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.white.withOpacity(0.06),
                                  ),
                                ),
                              ],
                              lineTouchData: LineTouchData(
                                touchTooltipData: LineTouchTooltipData(
                                  tooltipBgColor: const Color(0xFF14171A),
                                  getTooltipItems: (touchedSpots) {
                                    return touchedSpots.map((s) {
                                      final i = s.x.toInt();
                                      final day = _dayLabel(_dateAxis[i]);
                                      final count = s.y.toInt();
                                      return LineTooltipItem(
                                        "$day\n$count logins",
                                        const TextStyle(color: Colors.white),
                                      );
                                    }).toList();
                                  },
                                ),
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
