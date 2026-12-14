import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/aset_provider.dart';
import 'providers/sewa_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AsetProvider()..loadAset()),
        ChangeNotifierProvider(create: (_) => SewaProvider()..loadSewa()),
      ],
      child: const InvenRentApp(),
    ),
  );
}

class InvenRentApp extends StatelessWidget {
  const InvenRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InvenRent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      home: const HomeScreen(),
    );
  }
}