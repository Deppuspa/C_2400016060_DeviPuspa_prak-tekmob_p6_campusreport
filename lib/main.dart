import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const CampusReportApp());
}

class CampusReportApp extends StatelessWidget {
  const CampusReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusReport',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF7D),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}