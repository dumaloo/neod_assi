import 'package:flutter/material.dart';
import 'package:neod_assi/features/range_sections/range_sections_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NeoD Assignment',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const RangeSectionsScreen(),
    );
  }
}
