import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// IMPORT HALAMAN-HALAMAN
import 'SplashScreen.dart';
import 'Login.dart';
import 'Registrasi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tusbung',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),

      // HALAMAN PERTAMA
      home: const SplashScreen(),

      // ROUTES NAVIGASI
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const Registrasi(),
      },
    );
  }
}
