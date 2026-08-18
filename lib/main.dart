import 'dart:io';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/planner_home.dart';
import 'services/notification_service.dart';

// 1. Definišemo potpis Windows funkcije za AUMID
typedef SetAumidC = Int32 Function(Pointer<Utf16> appID);
typedef SetAumidDart = int Function(Pointer<Utf16> appID);

void main() async {
  // OBAVEZNO prvo inicijalizovati Flutter binding pre asinhronih poziva
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Ručno učitavamo shell32.dll i postavljamo AUMID samo na Windows-u
  if (Platform.isWindows) {
    try {
      final shell32 = DynamicLibrary.open('shell32.dll');
      final setAumid = shell32.lookupFunction<SetAumidC, SetAumidDart>(
          'SetCurrentProcessExplicitAppUserModelID');

      final aumid = 'com.dailyplanner.app'.toNativeUtf16();
      setAumid(aumid);
      calloc.free(aumid); // Oslobađamo memoriju

      print("AUMID je uspešno postavljen!");
    } catch (e) {
      print("Greška pri postavljanju AUMID-a: $e");
    }
  }

  // 3. Nastavljamo sa tvojom inicijalizacijom
  await initializeDateFormatting('sr_Latn');
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;
  bool _isEnglish = false;

  void _toggleDark() => setState(() => _isDark = !_isDark);
  void _toggleLanguage() => setState(() => _isEnglish = !_isEnglish);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF69F0AE),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF303030),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
        ),
        cardColor: const Color(0xFF3A3A3A),
        useMaterial3: true,
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: PlannerHome(
        isDark: _isDark,
        isEnglish: _isEnglish,
        onToggleDark: _toggleDark,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}