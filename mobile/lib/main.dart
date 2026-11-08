import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const HedefYksApp());
}

class HedefYksApp extends StatelessWidget {
  const HedefYksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hedef YKS',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(),
    );
  }
}