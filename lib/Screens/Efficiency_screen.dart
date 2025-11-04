// lib/Screens/efficiency_trend_page.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class EfficiencyTrendPage extends StatefulWidget {
  const EfficiencyTrendPage({Key? key}) : super(key: key);

  @override
  State<EfficiencyTrendPage> createState() => _EfficiencyTrendPageState();
}

class _EfficiencyTrendPageState extends State<EfficiencyTrendPage> {
  final supabase = Supabase.instance.client;

  bool _isLoading = true;
  String _selectedRange = 'Week';

  List<Map<String, dynamic>> _efficiencyData = [];
  double _avgEfficiency = 0.0;
  double _prediction = 0.0;
  bool _hasDrop = false;
  String _insight = '';

  @override
  void initState() {
    super.initState();
    _fetchEfficiencyData();
  }

  Future<void> _fetchEfficiencyData() async {
    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser?.id;

      DateTime endDate = DateTime.now();
      DateTime startDate;

      switch (_selectedRange) {
        case 'Week':
          startDate = endDate.subtract(const Duration(days: 7));
          break;
        case 'Month':
          startDate = endDate.subtract(const Duration(days: 30));
          break;
        case 'Year':
          startDate = endDate.subtract(const Duration(days: 365));
          break;
        default:
          startDate = endDate.subtract(const Duration(days: 7));
      }

      final response = await supabase
          .from('efficiency_data')
          .select()
          .eq('user_id', userId ?? '')
          .gte('date', startDate.toIso8601String())
          .lte('date', endDate.toIso8601String())
          .order('date', ascending: true);

      if (response.isEmpty) {
        _generateMockData();
      } else {
        setState(() {
          _efficiencyData = List<Map<String, dynamic>>.from(response);
          _avgEfficiency = _calculateAverageEfficiency();
          _hasDrop = _detectDownwardTrend();
          _prediction = _predictFutureEfficiency();
          _insight = _generateInsights();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching efficiency data: $e');
      _generateMockData();
    }
  }

  void _generateMockData() {
    List<Map<String, dynamic>> mockData = [];
    DateTime now = DateTime.now();

    int days = _selectedRange == 'Week'
        ? 7
        : (_selectedRange == 'Month' ? 30 : 365);

    for (int i = days; i >= 0; i--) {
      mockData.add({
        'date': now.subtract(Duration(days: i)).toIso8601String(),
        'efficiency': 85 + (10 * (0.5 - (i % 10) / 10)),
        'actual_output': 4.2 + (i % 5) * 0.3,
        'expected_output': 5.0,
      });
    }

    setState(() {
      _efficiencyData = mockData;
      _avgEfficiency = _calculateAverageEfficiency();
      _hasDrop = _detectDownwardTrend();
      _prediction = _predictFutureEfficiency();
      _insight = _generateInsights();
      _isLoading = false;
    });
  }

  double _calculateAverageEfficiency() {
    if (_efficiencyData.isEmpty) return 0.0;
    double sum = _efficiencyData.fold(
      0,
      (sum, item) => sum + (item['efficiency'] ?? 0),
    );
    return sum / _efficiencyData.length;
  }

  bool _detectDownwardTrend() {
    if (_efficiencyData.length < 3) return false;

    int consecutiveDrops = 0;
    for (int i = 1; i < _efficiencyData.length; i++) {
      if (_efficiencyData[i]['efficiency'] <
          _efficiencyData[i - 1]['efficiency']) {
        consecutiveDrops++;
        if (consecutiveDrops >= 3) return true;
      } else {
        consecutiveDrops = 0;
      }
    }
    return false;
  }

  double _predictFutureEfficiency() {
    if (_efficiencyData.length < 2) return _avgEfficiency;

    double recentAvg = 0;
    int recentDays = _efficiencyData.length > 3 ? 3 : _efficiencyData.length;

    for (
      int i = _efficiencyData.length - recentDays;
      i < _efficiencyData.length;
      i++
    ) {
      recentAvg += _efficiencyData[i]['efficiency'];
    }
    recentAvg /= recentDays;

    return recentAvg;
  }

  String _generateInsights() {
    if (_hasDrop) {
      return 'Performance declining. Schedule maintenance check.';
    } else if (_avgEfficiency >= 90) {
      return 'Excellent performance! System running optimally.';
    } else if (_avgEfficiency >= 80) {
      return 'Good performance. Minor optimization possible.';
    } else {
      return 'Low efficiency detected. Inspection recommended.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Efficiency Trend',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4FF00)),
            )
          : RefreshIndicator(
              onRefresh: _fetchEfficiencyData,
              color: const Color(0xFFD4FF00),
              backgroundColor: const Color(0xFF1A1A1A),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRangeSelector(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            'Average',
                            '${_avgEfficiency.toStringAsFixed(1)}%',
                            Icons.analytics,
                            const Color(0xFFD4FF00),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            'Prediction',
                            '${_prediction.toStringAsFixed(1)}%',
                            Icons.trending_up,
                            const Color(0xFF00D4AA),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildInsightCard(),
                    const SizedBox(height: 30),
                    const Text(
                      'Performance Chart',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildLineChart(),
                    const SizedBox(height: 30),
                    _buildDataTable(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRangeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ['Week', 'Month', 'Year'].map((range) {
          final isSelected = _selectedRange == range;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedRange = range);
                _fetchEfficiencyData();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFD4FF00)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  range,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _hasDrop
            ? const Color(0xFFFF6B6B).withOpacity(0.2)
            : const Color(0xFF00D4AA).withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _hasDrop ? const Color(0xFFFF6B6B) : const Color(0xFF00D4AA),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _hasDrop ? Icons.warning_amber_rounded : Icons.check_circle,
            color: _hasDrop ? const Color(0xFFFF6B6B) : const Color(0xFF00D4AA),
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _hasDrop ? 'Action Required' : 'System Healthy',
                  style: TextStyle(
                    color: _hasDrop
                        ? const Color(0xFFFF6B6B)
                        : const Color(0xFF00D4AA),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _insight,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.white.withOpacity(0.1),
                strokeWidth: 1,
              );
            },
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
                reservedSize: 30,
                interval: _efficiencyData.length / 5,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < _efficiencyData.length) {
                    final date = DateTime.parse(
                      _efficiencyData[value.toInt()]['date'],
                    );
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${date.day}/${date.month}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 10,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}%',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (_efficiencyData.length - 1).toDouble(),
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: _efficiencyData.asMap().entries.map((entry) {
                return FlSpot(
                  entry.key.toDouble(),
                  entry.value['efficiency'].toDouble(),
                );
              }).toList(),
              isCurved: true,
              gradient: const LinearGradient(
                colors: [Color(0xFFD4FF00), Color(0xFF00D4AA)],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFD4FF00).withOpacity(0.3),
                    const Color(0xFF00D4AA).withOpacity(0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTable() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Daily Records',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _efficiencyData.length > 7 ? 7 : _efficiencyData.length,
            separatorBuilder: (context, index) =>
                Divider(color: Colors.white.withOpacity(0.1), height: 1),
            itemBuilder: (context, index) {
              final data = _efficiencyData[_efficiencyData.length - 1 - index];
              final date = DateTime.parse(data['date']);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${date.day}/${date.month}/${date.year}',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    Text(
                      '${data['efficiency'].toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Color(0xFFD4FF00),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
