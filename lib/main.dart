import 'package:flutter/material.dart';
import 'package:pingwise/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PingwiseApp());
}

class PingwiseApp extends StatelessWidget {
  const PingwiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PINGWISE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF050508),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7B5CF6),
          brightness: Brightness.dark,
          primary: const Color(0xFF7B5CF6),
          surface: const Color(0xFF0D0D14),
          onSurface: Colors.white,
          error: const Color(0xFFFF3B30),
        ),
        fontFamily: 'SF Pro Display',
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Color(0xFF6B7280),
          indicatorColor: Color(0xFF7B5CF6),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0D14),
          elevation: 0.0,
          centerTitle: false,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
