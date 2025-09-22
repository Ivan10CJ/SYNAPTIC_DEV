import 'package:flutter/material.dart';
import 'package:control/login.dart';
import 'bd/database.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 👈 esto quita el banner
      home: LoginPage(),
    );
  }
}
