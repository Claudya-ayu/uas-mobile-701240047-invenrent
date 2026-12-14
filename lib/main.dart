import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/aset_provider.dart';
import 'providers/sewa_provider.dart';
import 'screens/aset_list_screen.dart'; 
// Nanti kalau HomeScreen sudah dibuat, import di atas diganti jadi:
// import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AsetProvider()),
        ChangeNotifierProvider(create: (_) => SewaProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InvenRent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // Sementara kita arahkan langsung ke AsetListScreen
      // Karena HomeScreen belum dibuat
      home: const AsetListScreen(), 
    );
  }
}