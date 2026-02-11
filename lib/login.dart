import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_page.dart';
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isAdmin = false;
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _uniqueCodeController = TextEditingController();

  
  Future<void> _handleLogin() async {
    try {
      if (isAdmin) {
        
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        _showSnackBar("Selamat Datang Admin!", Colors.green);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      } else {
        
        if (_uniqueCodeController.text == "7890") {
          _showSnackBar("Login Berhasil!", Colors.green);
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          });
        } else {
          _showSnackBar("Kode Unik Tidak Valid", Colors.red);
        }
      }
    } on FirebaseAuthException catch (e) {
     
      String message = "Terjadi Kesalahan";
      if (e.code == 'user-not-found') message = "Email tidak terdaftar";
      else if (e.code == 'wrong-password') message = "Password salah";
      _showSnackBar(message, Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isAdmin ? "Admin Login" : "User Login",
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(isAdmin ? "Masuk dengan akun pengelola" : "Masukkan kode akses Anda"),
              const SizedBox(height: 30),

              if (isAdmin) ...[
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email Admin", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                ),
              ] else ...[
                TextField(
                  controller: _uniqueCodeController,
                  decoration: const InputDecoration(
                    labelText: "Kode Unik",
                    hintText: "Contoh: 7890",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              const SizedBox(height: 25),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  child: const Text("MASUK"),
                ),
              ),

              TextButton(
                onPressed: () => setState(() => isAdmin = !isAdmin),
                child: Text(isAdmin ? "Login sebagai User Biasa" : "Login sebagai Admin"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}