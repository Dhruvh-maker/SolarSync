import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solarsync/Services/sync_services.dart';
import 'package:solarsync/Screens/Splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SyncService.initialize();

  // ✅ Make async
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Supabase before runApp
  await Supabase.initialize(
    url: 'https://omeyilbwuipgnwqgcuwy.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9tZXlpbGJ3dWlwZ253cWdjdXd5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyMjk0ODQsImV4cCI6MjA3NzgwNTQ4NH0.nBgaxAaAi_k4MyI_bmwgdCRuwNpuutBt7ewS-CiXAfM',
  );

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SolarSyncApp());
}

class SolarSyncApp extends StatelessWidget {
  const SolarSyncApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SolarSync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFD4FF00),
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        brightness: Brightness.dark,
      ),
      home: const SolarSyncSplashScreen(),
    );
  }
}
