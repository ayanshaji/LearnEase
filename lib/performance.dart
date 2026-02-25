import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  bool loading = true;
  String? error;

  // last 7 days buckets (oldest -> newest)
  late List<DateTime> _days;
  late List<int> _notesCounts;
  late List<int> _videosCounts;

  int _selectedIndex = 0; // 0=Notes, 1=Videos

  // ✅ Streak + consistency
  int _currentStreak = 0;
  int _bestStreak = 0;
  int _activeDays = 0; // within last 7 days (for selected type)
  int _consistencyScore = 0; // 0..100

  @override
  void initState() {
    super.initState();
    _initDays();
    _loadHistory();
  }

  void _initDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    _notesCounts = List.filled(7, 0);
    _videosCounts = List.filled(7, 0);
  }

  Future<void> _loadHistory() async {
    setState(() {
      loading = true;
      error = null;
      _notesCounts = List.filled(7, 0);
      _videosCounts = List.filled(7, 0);
      _currentStreak = 0;
      _bestStreak = 0;
      _activeDays = 0;
      _consistencyScore = 0;
    });

    try {
      final user = fb_auth.FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          error = "User not logged in";
          loading = false;
        });
        return;
      }

      final supabase = Supabase.instance.client;

      // fetch buffer days so we don't miss today's activities due to timezone
      final fromDate = _days.first.subtract(const Duration(days: 3));
      final res = await supabase
          .from('activity_history')
          .select('type, created_at, item_name')
          .eq('user_id', user.uid)
          .gte('created_at', fromDate.toIso8601String())
          .order('created_at', ascending: true);

      // map day -> index
      final dayToIndex = <String, int>{};
      for (int i = 0; i < _days.length; i++) {
        dayToIndex[_dayKey(_days[i])] = i;
      }

      for (final row in (res as List)) {
        final m = row as Map;
        final type = (m['type'] ?? '').toString().toLowerCase();
        final itemName = (m['item_name'] ?? '').toString().trim();

        // ✅ Ignore bad rows (prevents blank containers in history)
        if (itemName.isEmpty) continue;

        final createdAtRaw = (m['created_at'] ?? '').toString();
        DateTime? dt;
        try {
          dt = DateTime.parse(createdAtRaw).toLocal();
        } catch (_) {
          dt = null;
        }
        if (dt == null) continue;

        final key = _dayKey(dt);
        final idx = dayToIndex[key];
        if (idx == null) continue;

        if (type == 'notes') {
          _notesCounts[idx] += 1;
        } else if (type == 'videos') {
          _videosCounts[idx] += 1;
        }
      }

      // ✅ After loading counts, compute streak/consistency for current tab
      _recomputeStreakAndConsistency();

      setState(() => loading = false);
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // ✅ Recompute streak, best streak, active days, consistency score for the selected tab
  void _recomputeStreakAndConsistency() {
    final counts = _activeCounts;
    final active = counts.map((c) => c > 0).toList(); // bool per day

    // active days (last 7)
    _activeDays = active.where((x) => x).length;

    // consistency score
    _consistencyScore = ((_activeDays / 7.0) * 100).round();

    // best streak inside the 7-day window
    int best = 0;
    int run = 0;
    for (final a in active) {
      if (a) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    _bestStreak = best;

    // current streak ending today (walk backwards from last day)
    int current = 0;
    for (int i = active.length - 1; i >= 0; i--) {
      if (active[i]) {
        current++;
      } else {
        break;
      }
    }
    _currentStreak = current;
  }

  String _dayKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  List<int> get _activeCounts => _selectedIndex == 0 ? _notesCounts : _videosCounts;

  int get _totalNotes => _notesCounts.fold(0, (a, b) => a + b);
  int get _totalVideos => _videosCounts.fold(0, (a, b) => a + b);

  void _switchTab(int idx) {
    setState(() {
      _selectedIndex = idx;
      _recomputeStreakAndConsistency();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Performance",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey.shade900,
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _loadHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : (error != null)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary cards
                      Row(
                        children: [
                          Expanded(
                            child: _summaryCard(
                              title: "Notes Opened",
                              value: _totalNotes.toString(),
                              icon: Icons.description_outlined,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _summaryCard(
                              title: "Videos Opened",
                              value: _totalVideos.toString(),
                              icon: Icons.play_circle_outline,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ✅ Streak + Consistency cards (NEW)
                      Row(
                        children: [
                          Expanded(
                            child: _summaryCard(
                              title: "Current Streak",
                              value: "${_currentStreak} day${_currentStreak == 1 ? '' : 's'}",
                              icon: Icons.local_fire_department_outlined,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _summaryCard(
                              title: "Consistency (7 days)",
                              value: "$_consistencyScore%",
                              icon: Icons.verified_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Best streak (last 7 days): $_bestStreak day${_bestStreak == 1 ? '' : 's'}",
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                      ),

                      const SizedBox(height: 16),

                      // Tabs
                      Row(
                        children: [
                          _chip("Notes", 0, Colors.blue),
                          const SizedBox(width: 10),
                          _chip("Videos", 1, Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Text(
                        "Last 7 days",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Chart
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: BarChart(_barData()),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        _selectedIndex == 0
                            ? "Tip: Open at least 1 note daily to build your streak."
                            : "Tip: Watch at least 1 video daily to build your streak.",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.grey.shade800),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, int idx, Color activeColor) {
    final selected = _selectedIndex == idx;
    return GestureDetector(
      onTap: () => _switchTab(idx),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(selected ? 0.10 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              idx == 0 ? Icons.description_outlined : Icons.play_circle_outline,
              size: 18,
              color: selected ? Colors.white : activeColor,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartData _barData() {
    final counts = _activeCounts;

    final maxY = (counts.isEmpty ? 1 : counts.reduce((a, b) => a > b ? a : b)).toDouble();
    final safeMaxY = (maxY < 1) ? 1.0 : maxY + 1;

    return BarChartData(
      maxY: safeMaxY,
      gridData: FlGridData(show: true),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          tooltipPadding: const EdgeInsets.all(8),
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final day = _days[groupIndex];
            final label = DateFormat('EEE').format(day);
            return BarTooltipItem(
              "$label\n${rod.toY.toInt()}",
              const TextStyle(fontWeight: FontWeight.w600),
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
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              if (value % 1 != 0) return const SizedBox.shrink();
              return Text(
                value.toInt().toString(),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx < 0 || idx >= _days.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  DateFormat('E').format(_days[idx]),
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
                ),
              );
            },
          ),
        ),
      ),
      barGroups: List.generate(_days.length, (i) {
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: counts[i].toDouble(),
              width: 16,
              borderRadius: BorderRadius.circular(6),
              color: _selectedIndex == 0 ? Colors.blue : Colors.orange,
            ),
          ],
        );
      }),
    );
  }
}