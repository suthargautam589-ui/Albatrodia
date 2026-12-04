import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'screens/gate_screen.dart';
import 'screens/home_placeholder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  final prefs = await SharedPreferences.getInstance();
  final gatePassed = prefs.getBool(AppConfig.gatePassedStorageKey) ?? false;

  runApp(AlbertoriaApp(gatePassed: gatePassed));
}

class AlbertoriaApp extends StatelessWidget {
  final bool gatePassed;

  const AlbertoriaApp({super.key, required this.gatePassed});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070B14),
      ),
      home: gatePassed ? const HomePlaceholderScreen() : const GateScreen(),
    );
  }
}
