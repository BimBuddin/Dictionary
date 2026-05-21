import 'package:flutter/material.dart';
import 'screens/dictionary_screen.dart';

void main() {
  runApp(const DictionaryApp());
}

class DictionaryApp extends StatelessWidget {
  const DictionaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dictionary',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const DictionaryScreen(),
    );
  }
}
