import 'package:flutter/material.dart';
import 'screens/register_page.dart';
import 'screens/login_page.dart';
import 'screens/sell_page.dart';
import 'screens/authcheckscreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'REUSEIT App',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const AuthCheckScreen(),  
      routes: {
        '/register': (context) => const RegisterPage(),
        '/login': (context) => const LoginPage(),
        '/sell': (context) => const AddProductPage(),
      },
    );
  }
}
