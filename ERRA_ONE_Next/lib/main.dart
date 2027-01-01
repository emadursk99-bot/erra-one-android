import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/database/app_database.dart';
import 'features/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const ErraOneApp());
}

class ErraOneApp extends StatelessWidget {
  const ErraOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1769AA);
    return MaterialApp(
      title: 'ERRA ONE',
      debugShowCheckedModeBanner: false,
      locale: const Locale('bn'),
      supportedLocales: const [Locale('bn'), Locale('hi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      home: const HomeScreen(),
    );
  }
}
