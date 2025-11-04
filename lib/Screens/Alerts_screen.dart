// lib/Screens/alerts_page.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({Key? key}) : super(key: key);

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  late TabController _tabController;
  bool _isLoading = true;

  List<Map<String, dynamic>> _allAlerts = [];
  List<Map<String, dynamic>> _unreadAlerts = [];
  List<Map<String, dynamic>> _readAlerts = [];

  DateTime? _nextMaintenanceDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchAlerts();
    _calculateNextMaintenance();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAlerts() async {
    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('alerts')
          .select()
          .eq('user_id', userId ?? '')
          .order('created_at', ascending: false);

      if (response.isEmpty) {
        _generateMockAlerts();
      } else {
        setState(() {
          _allAlerts = List<Map<String, dynamic>>.from(response);
          _unreadAlerts = _allAlerts
              .where((alert) => !(alert['is_read'] ?? false))
              .toList();
          _readAlerts = _allAlerts
              .where((alert) => alert['is_read'] ?? false)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching alerts: $e');
      _generateMockAlerts();
    }
  }

  void _generateMockAlerts() {
    DateTime now = DateTime.now();

    _allAlerts = [
      {
        'id': '1',
        'type': 'warning',
        'title': 'Power Output Drop',
        'message': 'Output below average by 25%. Check panel cleanliness.',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'is_read': false,
        'priority': 'high',
      },
      {
        'id': '2',
        'type': 'info',
        'title': 'Maintenance Reminder',
        'message': 'Panel cleaning scheduled for tomorrow.',
        'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'is_read': false,
        'priority': 'medium',
      },
      {
        'id': '3',
        'type': 'success',
        'title': 'Peak Generation',
        'message': 'You reached 5.2kW today! New record.',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'is_read': true,
        'priority': 'low',
      },
      {
        'id': '4',
        'type': 'warning',
        'title': 'Efficiency Alert',
        'message': 'Efficiency dropped below 85% for 3 consecutive days.',
        'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
        'is_read': true,
        'priority': 'high',
      },
      {
        'id': '5',
        'type': 'info',
        'title': 'Tilt Angle Update',
        'message': 'Season changed. Consider adjusting tilt to 35°.',
        'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
        'is_read': true,
        'priority': 'medium',
      },
    ];

    setState(() {
      _unreadAlerts = _allAlerts
          .where((alert) => !(alert['is_read'] ?? false))
          .toList();
      _readAlerts = _allAlerts
          .where((alert) => alert['is_read'] ?? false)
          .toList();
      _isLoading = false;
    });
  }

  Future<void> _calculateNextMaintenance() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('efficiency_data')
          .select()
          .eq('user_id', userId ?? '')
          .order('date', ascending: false)
          .limit(7);

      if (response.isNotEmpty) {
        double avgEfficiency = 0;
        for (var data in response) {
          avgEfficiency += data['efficiency'] ?? 90;
        }
        avgEfficiency /= response.length;

        int daysUntilMaintenance = avgEfficiency > 90
            ? 30
            : (avgEfficiency > 80 ? 14 : 7);

        setState(() {
          _nextMaintenanceDate = DateTime.now().add(
            Duration(days: daysUntilMaintenance),
          );
        });
      } else {
        setState(() {
          _nextMaintenanceDate = DateTime.now().add(const Duration(days: 30));
        });
      }
    } catch (e) {
      print('Error calculating maintenance: $e');
      setState(() {
        _nextMaintenanceDate = DateTime.now().add(const Duration(days: 30));
      });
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
          'Alerts & Maintenance',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_unreadAlerts.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFFD4FF00),
              ),
              onPressed: _markAllAsRead,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD4FF00),
          indicatorWeight: 3,
          labelColor: const Color(0xFFD4FF00),
          unselectedLabelColor: Colors.white54,
          tabs: [
            Tab(text: 'Unread (${_unreadAlerts.length})'),
            Tab(text: 'Read (${_readAlerts.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4FF00)),
            )
          : RefreshIndicator(
              onRefresh: _fetchAlerts,
              color: const Color(0xFFD4FF00),
              backgroundColor: const Color(0xFF1A1A1A),
              child: Column(
                children: [
                  if (_nextMaintenanceDate != null) _buildMaintenanceCard(),

                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildAlertsList(_unreadAlerts),
                        _buildAlertsList(_readAlerts),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMaintenanceCard() {
    final daysUntil = _nextMaintenanceDate!.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD4FF00), Color(0xFFB8E600)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.build_circle,
              color: Colors.black,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Next Maintenance',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_nextMaintenanceDate!.day}/${_nextMaintenanceDate!.month}/${_nextMaintenanceDate!.year}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$daysUntil days remaining',
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              daysUntil <= 7 ? 'Soon' : 'Scheduled',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsList(List<Map<String, dynamic>> alerts) {
    if (alerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: Colors.white.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No alerts',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: alerts.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildAlertCard(alerts[index]);
      },
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final type = alert['type'] ?? 'info';
    final isRead = alert['is_read'] ?? false;
    final priority = alert['priority'] ?? 'low';

    Color color;
    IconData icon;

    switch (type) {
      case 'warning':
        color = const Color(0xFFFF9500);
        icon = Icons.warning_amber_rounded;
        break;
      case 'success':
        color = const Color(0xFF00D4AA);
        icon = Icons.check_circle;
        break;
      case 'error':
        color = const Color(0xFFFF6B6B);
        icon = Icons.error;
        break;
      default:
        color = const Color(0xFFD4FF00);
        icon = Icons.info;
    }

    final createdAt = DateTime.parse(alert['created_at']);
    final timeAgo = _getTimeAgo(createdAt);

    return Dismissible(
      key: Key(alert['id'].toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => _deleteAlert(alert['id']),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () => _markAsRead(alert['id']),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRead ? const Color(0xFF1A1A1A) : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(16),
            border: !isRead
                ? Border.all(color: color.withOpacity(0.3), width: 1)
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alert['title'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (priority == 'high')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B6B).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'HIGH',
                              style: TextStyle(
                                color: Color(0xFFFF6B6B),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alert['message'] ?? '',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Future<void> _markAsRead(String alertId) async {
    try {
      await supabase.from('alerts').update({'is_read': true}).eq('id', alertId);

      setState(() {
        final alert = _allAlerts.firstWhere((a) => a['id'] == alertId);
        alert['is_read'] = true;
        _unreadAlerts = _allAlerts
            .where((a) => !(a['is_read'] ?? false))
            .toList();
        _readAlerts = _allAlerts.where((a) => a['is_read'] ?? false).toList();
      });
    } catch (e) {
      print('Error marking as read: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      await supabase
          .from('alerts')
          .update({'is_read': true})
          .eq('user_id', userId ?? '')
          .eq('is_read', false);

      await _fetchAlerts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All alerts marked as read'),
            backgroundColor: Color(0xFFD4FF00),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error marking all as read: $e');
    }
  }

  Future<void> _deleteAlert(String alertId) async {
    try {
      await supabase.from('alerts').delete().eq('id', alertId);

      setState(() {
        _allAlerts.removeWhere((a) => a['id'] == alertId);
        _unreadAlerts = _allAlerts
            .where((a) => !(a['is_read'] ?? false))
            .toList();
        _readAlerts = _allAlerts.where((a) => a['is_read'] ?? false).toList();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alert deleted'),
            backgroundColor: Color(0xFFD4FF00),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error deleting alert: $e');
    }
  }
}
