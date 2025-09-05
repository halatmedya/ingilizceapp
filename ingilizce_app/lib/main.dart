import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const IngilizceApp());
}

class IngilizceApp extends StatelessWidget {
  const IngilizceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'İngilizce Öğrenme',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF), // canlı, çocuk dostu ana renk
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFDFCFB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
