import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // เปลี่ยนหน้าแรกเป็น Login

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood Tracker',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black, primary: Colors.black),
        useMaterial3: true,
      ),
      // เริ่มต้นที่หน้า LoginScreen
      home: const LoginScreen(),
    );
  }
}