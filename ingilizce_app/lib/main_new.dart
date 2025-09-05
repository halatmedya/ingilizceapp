import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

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
          seedColor: const Color(0xFF8B7355),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
