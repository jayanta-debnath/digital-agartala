import 'package:digital_agartala/theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digital Agartala',
      theme: DigitalAgartalaTheme.light,
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
