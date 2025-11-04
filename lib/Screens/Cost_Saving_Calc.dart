import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:solarsync/Services/supabase_config.dart';

class SavingsCalculatorPage extends StatefulWidget {
  const SavingsCalculatorPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SavingsCalculatorPageState createState() => _SavingsCalculatorPageState();
}

class _SavingsCalculatorPageState extends State<SavingsCalculatorPage> {
  double electricityRate = 7.50; // ₹ per kWh
  double totalEnergyProduced = 0;
  double totalSavings = 0;
  double co2Avoided = 0;

  @override
  void initState() {
    super.initState();
    _loadSavingsData();
  }

  Future<void> _loadSavingsData() async {
    // Fetch total energy from database
    final response = await SupabaseConfig.client
        .from('energy_data')
        .select('energy_produced')
        .gte(
          'timestamp',
          DateTime.now().subtract(Duration(days: 365)).toIso8601String(),
        );

    double total = 0;
    for (var record in response) {
      total += (record['energy_produced'] as num).toDouble();
    }

    setState(() {
      totalEnergyProduced = total;
      totalSavings = total * electricityRate;
      co2Avoided = total * 0.82; // 0.82 kg CO2 per kWh (India grid average)
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cost Savings'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Savings Card
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.currency_rupee, size: 50, color: Colors.green),
                    SizedBox(height: 10),
                    Text(
                      '₹${totalSavings.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                    Text(
                      'Total Savings This Year',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Breakdown Cards
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    'Energy Produced',
                    '${totalEnergyProduced.toStringAsFixed(1)} kWh',
                    Icons.bolt,
                    Colors.amber,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildInfoCard(
                    'CO₂ Avoided',
                    '${co2Avoided.toStringAsFixed(1)} kg',
                    Icons.eco,
                    Colors.green,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // Electricity Rate Input
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Electricity Rate',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Text('₹', style: TextStyle(fontSize: 18)),
                        Expanded(
                          child: Slider(
                            value: electricityRate,
                            min: 3.0,
                            max: 12.0,
                            divisions: 90,
                            label: '₹${electricityRate.toStringAsFixed(2)}',
                            onChanged: (value) {
                              setState(() {
                                electricityRate = value;
                                totalSavings =
                                    totalEnergyProduced * electricityRate;
                              });
                            },
                          ),
                        ),
                        Text('${electricityRate.toStringAsFixed(2)} / kWh'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Monthly Breakdown
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Savings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(show: true),
                          titlesData: FlTitlesData(show: true),
                          borderData: FlBorderData(show: true),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _getMonthlySavingsData(),
                              isCurved: true,
                              color: Colors.green,
                              barWidth: 3,
                              dotData: FlDotData(show: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Environmental Impact
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🌍 Environmental Impact',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 15),
                    _buildImpactRow(
                      '🌳 Trees Planted Equivalent',
                      '${(co2Avoided / 21).toStringAsFixed(0)} trees',
                    ),
                    _buildImpactRow(
                      '🚗 Car Miles Avoided',
                      '${(co2Avoided / 0.411).toStringAsFixed(0)} km',
                    ),
                    _buildImpactRow(
                      '💡 LED Bulbs Powered',
                      '${(totalEnergyProduced / 0.01).toStringAsFixed(0)} hours',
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

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: color),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14)),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getMonthlySavingsData() {
    // Mock data - replace with real data from database
    return List.generate(12, (index) {
      return FlSpot(index.toDouble(), 500 + (index * 100) + (50 * (index % 3)));
    });
  }
}
