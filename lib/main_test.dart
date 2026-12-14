
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'screens/add_report_screen.dart';

void main() {
  databaseFactory = databaseFactoryFfiWeb;
  runApp(const BusWatchTestApp());
}

class BusWatchTestApp extends StatelessWidget {
  const BusWatchTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'BusWatch Campus Test',
      debugShowCheckedModeBanner: false,
      home: TestHomeScreen(),
    );
  }
}

class TestHomeScreen extends StatelessWidget {
  const TestHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BusWatch Campus Test'),
      ),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Ouvrir Signalement'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddReportScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
