import 'package:flutter/material.dart';
import 'package:idscan/screens/scanner_screen.dart';
import 'utils/screenshot_prevention.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ScreenshotPrevention.disableScreenshots();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ID Scanner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ScannerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}