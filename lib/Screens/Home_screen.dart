// lib/Screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:solarsync/Screens/Alerts_screen.dart';
import 'package:solarsync/Screens/Cost_Saving_Calc.dart';
import 'package:solarsync/Screens/Efficiency_screen.dart';
import 'package:solarsync/Screens/Tilt_Calculator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SolarHomePage extends StatefulWidget {
  const SolarHomePage({Key? key}) : super(key: key);

  @override
  State<SolarHomePage> createState() => _SolarHomePageState();
}

class _SolarHomePageState extends State<SolarHomePage> {
  int _selectedIndex = 0;
  final supabase = Supabase.instance.client;

  // Dashboard data
  String userName = 'User';
  double powerGeneration = 0.0;
  double consumption = 0.0;
  double efficiency = 0.0;
  double todaysSavings = 0.0;
  double weeklyGrowth = 0.0;

  // Weekly efficiency data (Mon-Sun)
  List<double> weeklyEfficiency = [0.6, 0.8, 0.7, 0.9, 0.85, 0.95, 0.75];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadDashboardData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        String email = user.email ?? '';
        String name = email.split('@')[0];
        name = name.isNotEmpty
            ? name[0].toUpperCase() + name.substring(1)
            : 'User';

        setState(() {
          userName = name;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        powerGeneration = 4.2;
        consumption = 2.8;
        efficiency = 94.0;
        todaysSavings = 12.0;
        weeklyGrowth = 12.0;
        weeklyEfficiency = [0.6, 0.8, 0.7, 0.9, 0.85, 0.95, 0.75];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: Color(0xFFD4FF00)),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await supabase.auth.signOut();
      if (mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4FF00)),
            )
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: const Color(0xFFD4FF00),
                backgroundColor: const Color(0xFF1A1A1A),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with Profile
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: _logout,
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFD4FF00),
                                      border: Border.all(
                                        color: const Color(0xFFD4FF00),
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.black,
                                      size: 28,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hi, $userName',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AlertsPage(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1A),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.notifications_outlined,
                                  color: Color(0xFFD4FF00),
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Dashboard Cards Grid
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1,
                          children: [
                            _buildDashboardCard(
                              title: 'Power Generation',
                              value: powerGeneration.toStringAsFixed(1),
                              unit: 'kW',
                              icon: Icons.wb_sunny,
                              color: const Color(0xFFD4FF00),
                              textColor: Colors.black,
                            ),
                            _buildDashboardCard(
                              title: 'Consumption',
                              value: consumption.toStringAsFixed(1),
                              unit: 'kW',
                              icon: Icons.flash_on,
                              color: const Color(0xFF2A2A2A),
                              textColor: Colors.white,
                              iconColor: const Color(0xFFFF9500),
                            ),
                            _buildDashboardCard(
                              title: 'Efficiency',
                              value: efficiency.toStringAsFixed(0),
                              unit: '%',
                              icon: Icons.eco,
                              color: const Color(0xFF2A2A2A),
                              textColor: Colors.white,
                              iconColor: const Color(0xFF00D4AA),
                            ),
                            _buildDashboardCard(
                              title: 'Today\'s Savings',
                              value: '\$${todaysSavings.toStringAsFixed(0)}',
                              unit: '',
                              icon: Icons.attach_money,
                              color: const Color(0xFFFFB84D),
                              textColor: Colors.black,
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Efficiency Trend Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Efficiency Trend',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const EfficiencyTrendPage(),
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.arrow_forward_ios,
                                color: Color(0xFFD4FF00),
                                size: 20,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Trend Chart Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'This Week',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFD4FF00,
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.trending_up,
                                          color: Color(0xFFD4FF00),
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '+${weeklyGrowth.toStringAsFixed(0)}%',
                                          style: const TextStyle(
                                            color: Color(0xFFD4FF00),
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  return SizedBox(
                                    height: 120,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        _buildBarChart(
                                          'Mon',
                                          weeklyEfficiency[0],
                                        ),
                                        _buildBarChart(
                                          'Tue',
                                          weeklyEfficiency[1],
                                        ),
                                        _buildBarChart(
                                          'Wed',
                                          weeklyEfficiency[2],
                                        ),
                                        _buildBarChart(
                                          'Thu',
                                          weeklyEfficiency[3],
                                        ),
                                        _buildBarChart(
                                          'Fri',
                                          weeklyEfficiency[4],
                                        ),
                                        _buildBarChart(
                                          'Sat',
                                          weeklyEfficiency[5],
                                        ),
                                        _buildBarChart(
                                          'Sun',
                                          weeklyEfficiency[6],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Recent Activity Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Recent Activity',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AlertsPage(),
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.arrow_forward_ios,
                                color: Color(0xFFD4FF00),
                                size: 20,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Activity Items
                        _buildActivityItem(
                          icon: Icons.wb_sunny_outlined,
                          title: 'Peak generation reached',
                          subtitle: 'You have reached ${powerGeneration + 1}kW',
                          time: 'Today',
                          iconColor: const Color(0xFFFF9500),
                        ),

                        const SizedBox(height: 12),

                        _buildActivityItem(
                          icon: Icons.cleaning_services_outlined,
                          title: 'Panel cleaning reminder',
                          subtitle: 'Scheduled for tomorrow',
                          time: 'Today',
                          iconColor: const Color(0xFF00D4AA),
                        ),

                        const SizedBox(height: 12),

                        _buildActivityItem(
                          icon: Icons.calculate_outlined,
                          title: 'Tilt angle optimized',
                          subtitle: 'Updated to 35° for season',
                          time: 'Yesterday',
                          iconColor: const Color(0xFFD4FF00),
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFD4FF00),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home, 0),
            _buildNavItem(Icons.flash_on, 1),
            _buildNavItem(Icons.calculate_outlined, 2),
            _buildNavItem(Icons.bar_chart_rounded, 3),
            _buildNavItem(Icons.savings_outlined, 4),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
    required Color textColor,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor != null
                  ? iconColor.withOpacity(0.2)
                  : Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor ?? textColor, size: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor.withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        unit,
                        style: TextStyle(
                          color: textColor.withOpacity(0.7),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(String day, double percentage) {
    return Flexible(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 28,
            height: 80 * percentage,
            decoration: BoxDecoration(
              color: const Color(0xFFD4FF00),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            day,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);

        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EfficiencyTrendPage()),
            );
            break;
          case 2:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TiltCalculatorPage()),
            );
            break;
          case 3:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlertsPage()),
            );
            break;
          case 4:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SavingsCalculatorPage()),
            );
            break;
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFFD4FF00) : Colors.black,
          size: 28,
        ),
      ),
    );
  }
}
