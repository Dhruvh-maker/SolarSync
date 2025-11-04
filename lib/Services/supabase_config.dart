import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static late SupabaseClient client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://omeyilbwuipgnwqgcuwy.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9tZXlpbGJ3dWlwZ253cWdjdXd5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyMjk0ODQsImV4cCI6MjA3NzgwNTQ4NH0.nBgaxAaAi_k4MyI_bmwgdCRuwNpuutBt7ewS-CiXAfM',
    );

    // ✅ Assign the initialized Supabase client here
    client = Supabase.instance.client;
  }
}
