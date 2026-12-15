import 'package:flutter/material.dart';

import 'screens/add_report_screen.dart';

void main() {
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
        title: const Text('BusWatch Campus'),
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
