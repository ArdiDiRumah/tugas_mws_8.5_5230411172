import 'package:flutter/material.dart';
import 'package:tugas_85_app/auth/auth_service.dart';
import 'package:tugas_85_app/auth/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _prodiController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false; // Tambahan untuk loading state

void _register() async {
    String name = _nameController.text.trim();
    String npm = _npmController.text.trim();
    String prodi = _prodiController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // 1. Validasi Input Kosong
    if (name.isEmpty ||
        npm.isEmpty ||
        prodi.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      _showCustomSnackBar(
        message: 'Semua bidang harus diisi!',
        isError: true,
      );
      return;
    }

    // 2. Validasi Format Email (HARUS @gmail.com)
    // Ini bagian perbaikannya:
    if (!email.endsWith('@gmail.com')) {
      _showCustomSnackBar(
        message: 'Email harus menggunakan @gmail.com',
        isError: true,
      );
      return; // Berhenti di sini, jangan lanjut register
    }

    setState(() => _isLoading = true); // Mulai loading

    // Proses Register
    final user = await AuthService().register(
      email,
      password,
      name,
      npm,
      prodi,
    );

    setState(() => _isLoading = false); // Selesai loading

    if (user != null) {
      // --- SUKSES ---
      if (!mounted) return;
      
      _showCustomSnackBar(
        message: 'Registrasi Berhasil! Silakan Login.',
        isError: false,
      );

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      // --- GAGAL ---
      if (!mounted) return;
      _showCustomSnackBar(
        message: 'Registrasi gagal. Email mungkin sudah ada.',
        isError: true,
      );
    }
  }

  // =======================================================
  // FUNGSI NOTIFIKASI KEREN (CUSTOM SNACKBAR)
  // =======================================================
  void _showCustomSnackBar({required String message, required bool isError}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            // Ikon Indikator
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            
            // Teks Pesan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isError ? "Gagal" : "Berhasil",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFD32F2F) : const Color(0xFF388E3C),
        behavior: SnackBarBehavior.floating, // Mengambang
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        elevation: 4,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. GAMBAR ATAS (HEADER)
            Container(
              height: size.height * 0.30,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/register2.png"), 
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                ),
              ),
            ),

            // 2. FORM REGISTRASI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Sign up to get started!",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // NAMA LENGKAP
                  _buildLabel("Full Name"),
                  TextField(
                    controller: _nameController,
                    decoration: _buildInputDecoration(),
                  ),
                  const SizedBox(height: 16),

                  // NPM
                  _buildLabel("NPM"),
                  TextField(
                    controller: _npmController,
                    decoration: _buildInputDecoration(),
                    keyboardType: TextInputType.number, // Keyboard angka
                  ),
                  const SizedBox(height: 16),

                  // PRODI
                  _buildLabel("Program Studi"),
                  TextField(
                    controller: _prodiController,
                    decoration: _buildInputDecoration(),
                  ),
                  const SizedBox(height: 16),

                  // EMAIL
                  _buildLabel("Email Address"),
                  TextField(
                    controller: _emailController,
                    decoration: _buildInputDecoration(),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),

                  // PASSWORD
                  _buildLabel("Password"),
                  TextField(
                    controller: _passwordController,
                    obscureText: _isObscure,
                    decoration: _buildInputDecoration().copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            _isObscure = !_isObscure;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // TOMBOL REGISTER
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: _isLoading ? null : _register, // Disable saat loading
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "Sign Up",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // FOOTER LOGIN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                          );
                        },
                        child: const Text(
                          "Sign In",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        "$label*",
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  InputDecoration _buildInputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black, width: 2),
      ),
    );
  }
}