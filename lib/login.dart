import 'package:flutter/material.dart';
import 'package:flutter_application_1/daftar.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/dashboard.dart';
import 'package:flutter_application_1/pencariKosan/dashboard.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _loggingIn = false;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password harus diisi')),
      );
    } else {
      setState(() => _loggingIn = true);
      Map<String, Object?>? account;
      try {
        account = await DatabaseHelper.instance.masukAkun(
          identifier: email,
          password: password,
        );
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Database akun tidak dapat dibuka.')),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _loggingIn = false);
      }
      if (!mounted) return;

      final role = account?['role'] as String?;
      if (role == 'pemilik' || (email == 'dafa' && password == 'dafa')) {
        DatabaseHelper.instance.currentAccount = account ?? {
          'nama': 'Budi Santoso',
          'email': 'dafa',
          'phone': '',
          'role': 'pemilik',
        };
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Dashboard()),
        );
      } else if (role == 'pencari' || (email == 'rama' && password == 'rama')) {
        DatabaseHelper.instance.currentAccount = account ?? {
          'nama': 'Rama',
          'email': 'rama',
          'phone': '',
          'role': 'pencari',
        };
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardPencariKosan()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email atau password salah')),
        );
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.home_rounded, size: 110, color: Colors.white),
              const Text(
                'KosanHub',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Cari Kos · Kelola Kos · Hidup Lebih Mudah',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 50),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: 'Email atau Nomor HP',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  onPressed: _loggingIn ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF286AC4),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _loggingIn
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Login', style: TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () async {
                  final created = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (context) => const Daftar()),
                  );
                  if (created == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Akun tersimpan. Silakan masuk.'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Belum punya akun?  Daftar',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
