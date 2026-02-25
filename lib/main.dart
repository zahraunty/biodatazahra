import 'package:flutter/material.dart';
// Sesuaikan 'biodatazahra' dengan nama project kamu di pubspec.yaml
import 'package:biodatazahra/biodata/pages/page_list.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Biodata',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PageListBiodata(), // Memanggil file page_list.dart
    );
  }
}