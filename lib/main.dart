import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart'; // TAMBAHKAN INI
import 'core/theme/app_theme.dart';
import 'features/activity_tracker/data/models/activity_model.dart';
import 'features/activity_tracker/presentation/pages/home_page.dart';
import 'features/activity_tracker/presentation/providers/activity_provider.dart';
import 'features/activity_tracker/presentation/providers/timer_provider.dart';

void main() async {
  // Pastikan Flutter diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Inisialisasi Hive dengan Flutter
    await Hive.initFlutter();
    
    // Inisialisasi date formatting untuk locale Indonesia
    await initializeDateFormatting('id_ID', null); // TAMBAHKAN INI
    
    // Register Hive adapter untuk ActivityModel
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ActivityModelAdapter());
      print('[main] Registered ActivityModelAdapter');
    } else {
      print('[main] ActivityModelAdapter already registered');
    }

    print('✅ Hive & Intl initialized successfully');
  } catch (e) {
    print('❌ Error initializing: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TimerProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => ActivityProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Activity Tracker - H1D023019',
        theme: AppTheme.lightTheme(),
        debugShowCheckedModeBanner: false,
        home: const HomePage(),
      ),
    );
  }
}