import 'package:supabase_flutter/supabase_flutter.dart';

class SolarDataService {
  final supabase = Supabase.instance.client;

  /// Fetch latest solar data for dashboard
  Future<Map<String, dynamic>?> fetchLatestSolarData() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('solar_data')
          .select()
          .eq('user_id', userId!)
          .order('date', ascending: false)
          .limit(1)
          .single();

      return response;
    } catch (e) {
      print('Error fetching solar data: $e');
      return null;
    }
  }

  /// Fetch solar data for a date range
  Future<List<Map<String, dynamic>>> fetchSolarDataRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('solar_data')
          .select()
          .eq('user_id', userId!)
          .gte('date', startDate.toIso8601String())
          .lte('date', endDate.toIso8601String())
          .order('date', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching solar data range: $e');
      return [];
    }
  }

  /// Insert new solar data reading
  Future<bool> insertSolarData({
    required double actualOutput,
    required double expectedOutput,
    DateTime? date,
  }) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      await supabase.from('solar_data').insert({
        'user_id': userId,
        'date': (date ?? DateTime.now()).toIso8601String(),
        'actual_output': actualOutput,
        'expected_output': expectedOutput,
        'efficiency': (actualOutput / expectedOutput) * 100,
      });

      return true;
    } catch (e) {
      print('Error inserting solar data: $e');
      return false;
    }
  }

  /// Calculate daily efficiency
  double calculateDailyEfficiency(double actual, double expected) {
    if (expected == 0) return 0;
    return (actual / expected) * 100;
  }

  /// Check for alerts based on output
  Future<String?> checkForAlerts() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      // Get last 7 days of data
      final response = await supabase
          .from('solar_data')
          .select()
          .eq('user_id', userId!)
          .order('date', ascending: false)
          .limit(7);

      if (response.isEmpty) return null;

      // Calculate average output
      double avgOutput = 0;
      for (var data in response) {
        avgOutput += data['actual_output'];
      }
      avgOutput /= response.length;

      // Check today's output
      double todayOutput = response.first['actual_output'];

      if (todayOutput < avgOutput * 0.7) {
        // Create alert
        await createAlert(
          type: 'warning',
          title: 'Power Output Drop',
          message:
              'Output below average by ${((1 - todayOutput / avgOutput) * 100).toStringAsFixed(0)}%. Check panel cleanliness.',
          priority: 'high',
        );
        return 'Low output detected';
      }

      return null;
    } catch (e) {
      print('Error checking for alerts: $e');
      return null;
    }
  }

  // ============== EFFICIENCY DATA OPERATIONS ==============

  /// Fetch efficiency data for trend analysis
  Future<List<Map<String, dynamic>>> fetchEfficiencyData({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('efficiency_data')
          .select()
          .eq('user_id', userId!)
          .gte('date', startDate.toIso8601String())
          .lte('date', endDate.toIso8601String())
          .order('date', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching efficiency data: $e');
      return [];
    }
  }

  /// Insert efficiency record
  Future<bool> insertEfficiencyData({
    required double efficiency,
    required double actualOutput,
    required double expectedOutput,
    DateTime? date,
  }) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      await supabase.from('efficiency_data').insert({
        'user_id': userId,
        'date': (date ?? DateTime.now()).toIso8601String(),
        'efficiency': efficiency,
        'actual_output': actualOutput,
        'expected_output': expectedOutput,
      });

      return true;
    } catch (e) {
      print('Error inserting efficiency data: $e');
      return false;
    }
  }

  // ============== ALERTS OPERATIONS ==============

  /// Create new alert
  Future<bool> createAlert({
    required String type,
    required String title,
    required String message,
    String priority = 'medium',
  }) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      await supabase.from('alerts').insert({
        'user_id': userId,
        'type': type,
        'title': title,
        'message': message,
        'priority': priority,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Error creating alert: $e');
      return false;
    }
  }

  /// Fetch all alerts
  Future<List<Map<String, dynamic>>> fetchAlerts() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('alerts')
          .select()
          .eq('user_id', userId!)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching alerts: $e');
      return [];
    }
  }

  // ============== USER SETTINGS OPERATIONS ==============

  /// Save tilt calculator settings
  Future<bool> saveTiltSettings({
    required double latitude,
    required double longitude,
    required String season,
    required double tiltAngle,
  }) async {
    try {
      final userId = supabase.auth.currentUser?.id;

      await supabase.from('user_settings').upsert({
        'user_id': userId,
        'latitude': latitude,
        'longitude': longitude,
        'season': season,
        'tilt_angle': tiltAngle,
        'updated_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Error saving tilt settings: $e');
      return false;
    }
  }

  /// Fetch user settings
  Future<Map<String, dynamic>?> fetchUserSettings() async {
    try {
      final userId = supabase.auth.currentUser?.id;

      final response = await supabase
          .from('user_settings')
          .select()
          .eq('user_id', userId!)
          .single();

      return response;
    } catch (e) {
      print('Error fetching user settings: $e');
      return null;
    }
  }
}
