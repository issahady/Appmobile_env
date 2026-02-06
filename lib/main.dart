import 'package:appenvironement/pages/citizen_page.dart';
import 'package:appenvironement/pages/minister_page.dart';
import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion Déchets Plastiques',
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/citizen': (context) => CitizenDashboard(),
        '/minister': (context) => MinisterDashboard(),
      },
    );
  }
}
