import 'package:flutter/material.dart';
import 'Login.dart'; // pastikan file login.dart ada dan jalurnya benar

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    // Pindah ke login setelah 6 detik
    Future.delayed(const Duration(seconds: 6), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon + Document
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(1),
                  child: Image.asset(
                    'assets/image/Logo_Scan.png',
                    width: 93,
                    height: 110,
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  "Tusbung",
                  style: TextStyle(
                    color: Color(0xFF005AA9),
                    fontWeight: FontWeight.bold,
                    fontSize: 40,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Loading Indicator
            const SizedBox(
              width: 45,
              height: 45,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: Color(0xFF005AA9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
