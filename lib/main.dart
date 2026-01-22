import 'package:flutter/material.dart';
import 'screens/decision_screen.dart';

void main() {
  runApp(const PodejmowatoinatorApp());
}

class PodejmowatoinatorApp extends StatelessWidget {
  const PodejmowatoinatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Podejmowatoinator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const DecisionScreen(),
    );
  }
}

