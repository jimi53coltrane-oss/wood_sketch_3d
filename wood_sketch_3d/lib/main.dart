import 'package:flutter/material.dart';

import 'screens/home_page.dart';

void main() {
  runApp(const WoodSketchApp());
}

class WoodSketchApp extends StatelessWidget {
  const WoodSketchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wood Sketch 3D',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const HomePage(),
    );
  }
}
