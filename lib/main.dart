import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const BusWatchApp());

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});
  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'BusWatch Campus',
    debugShowCheckedModeBanner: false,
    home: HomeScreen(),
  );
}