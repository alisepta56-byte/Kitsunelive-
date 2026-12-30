import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onGoogle;
  const LoginPage({super.key, required this.onGoogle});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  Widget tombol(String teks, VoidCallback aksi, {bool google = false}) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: aksi,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF2A0A5E),
          elevation: 8,
          shadowColor: const Color(0xFFFF2FB3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (google) const Text('G  ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFEA4335))),
          if (!google) const Icon(Icons.account_circle, size: 26, color: Color(0xFF8E24AA)),
          if (!google) const SizedBox(width: 8),
          Text(teks, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/images/latar_login.webp', fit: BoxFit.cover)),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 3),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                boxShadow: const [BoxShadow(color: Color(0xAAFF2FB3), blurRadius: 36, spreadRadius: 2)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Image.asset('assets/images/logo_kitsune.webp', width: 245, height: 245, fit: BoxFit.cover),
              ),
            ),
            const Spacer(flex: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(children: [
                tombol('Google Login', widget.onGoogle, google: true),
                const SizedBox(height: 14),
                tombol('Account Login', () {}),
                const SizedBox(height: 18),
                const Text(
                  'Dengan masuk, kamu menyetujui\nPerjanjian Pengguna dan Kebijakan Privasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 22),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
