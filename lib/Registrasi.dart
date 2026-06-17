import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Registrasi extends StatefulWidget {
  const Registrasi({super.key});

  @override
  State<Registrasi> createState() => _RegistrasiState();
}

class _RegistrasiState extends State<Registrasi> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController namaController = TextEditingController();
  final TextEditingController ulpController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final TextEditingController ulangPassController = TextEditingController();

  bool isLoading = false;
  bool _isPasswordVisible = false;
  bool _isUlangPasswordVisible = false;

  // ================= VALIDASI PASSWORD =================
  bool _isPasswordValid(String password) {
    final regex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$');
    return regex.hasMatch(password);
  }

  // ================= REGISTRASI USER =================
  Future<void> registerUser() async {
    String email = emailController.text.trim();
    String nama = namaController.text.trim();
    String ulp = ulpController.text.trim();
    String pass = passController.text.trim();
    String ulangPass = ulangPassController.text.trim();

    if (email.isEmpty ||
        nama.isEmpty ||
        ulp.isEmpty ||
        pass.isEmpty ||
        ulangPass.isEmpty) {
      _showMessage("Semua field harus diisi");
      return;
    }

    if (!_isPasswordValid(pass)) {
      _showMessage(
        "Password minimal 6 karakter dan harus mengandung huruf besar, huruf kecil, dan angka",
      );
      return;
    }

    if (pass != ulangPass) {
      _showMessage("Password dan ulang password tidak sama");
      return;
    }

    try {
      setState(() => isLoading = true);

      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );

      String uid = userCredential.user?.uid ?? "";
      if (uid.isEmpty) {
        _showMessage("Gagal mendapatkan UID pengguna");
        return;
      }

      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "uid": uid,
        "email": email,
        "nama": nama,
        "ulp": ulp,
        "role": "petugas",
        "created_at": Timestamp.now(),
      });

      _showMessage("Registrasi berhasil");

      Future.delayed(const Duration(milliseconds: 800), () {
        Navigator.pushReplacementNamed(context, "/login");
      });
    } on FirebaseAuthException catch (e) {
      String message = "Terjadi kesalahan";

      if (e.code == "email-already-in-use") {
        message = "Email sudah terdaftar";
      } else if (e.code == "invalid-email") {
        message = "Format email tidak valid";
      } else if (e.code == "weak-password") {
        message = "Password terlalu lemah";
      }

      _showMessage(message);
    } catch (e) {
      _showMessage("Error: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ================= SNACKBAR =================
  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),

              const Text(
                "REGISTER AKUN",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 30),

              Container(
                width: 330,
                padding:
                const EdgeInsets.symmetric(horizontal: 25, vertical: 35),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(3, 4),
                    )
                  ],
                  color: Colors.white,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration("Email"),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: namaController,
                      decoration: _inputDecoration("Nama Petugas"),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: ulpController,
                      decoration: _inputDecoration("ULP"),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: passController,
                      obscureText: !_isPasswordVisible,
                      decoration: _inputDecoration(
                        "Password",
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: ulangPassController,
                      obscureText: !_isUlangPasswordVisible,
                      decoration: _inputDecoration(
                        "Ulang Password",
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isUlangPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isUlangPasswordVisible =
                              !_isUlangPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          padding:
                          const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                            color: Colors.white)
                            : const Text(
                          "REGISTER",
                          style: TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding:
                          const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "KEMBALI",
                          style: TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= INPUT DECORATION =================
  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
