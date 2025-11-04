import 'package:solarsync/Services/supabase_config.dart';
import 'package:solarsync/Services/weather_services.dart';
import 'package:workmanager/workmanager.dart';

class SyncService {
  static const String _syncTaskName = 'solar_data_sync';

  /// Initialize background sync
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);

    // Schedule periodic sync every 15 minutes
    await Workmanager().registerPeriodicTask(
      _syncTaskName,
      _syncTaskName,
      frequency: Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Cancel sync
  static Future<void> cancel() async {
    await Workmanager().cancelByUniqueName(_syncTaskName);
  }
}

/// Background task dispatcher
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Fetch and sync data
      // This runs in background even when app is closed

      // Example: Sync weather data
      final panels = await SupabaseConfig.client
          .from('solar_panels')
          .select()
          .eq('user_id', 'USER_ID'); // Get from secure storage

      for (final panel in panels) {
        await WeatherService.saveWeatherData(
          panel['id'],
          panel['latitude'],
          panel['longitude'],
        );
      }

      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
}
