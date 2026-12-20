import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onGoogle;
  const LoginPage({super.key, required this.onGoogle});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 16))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget kolom(String foto, bool naik) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, (naik ? -1 : 1) * 55 * _c.value),
        child: Column(children: [
          for (int i = 0; i < 4; i++)
            Container(
              width: 108,
              height: 152,
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                image: DecorationImage(
                    image: AssetImage(foto), fit: BoxFit.cover),
              ),
            ),
        ]),
      ),
    );
  }

  Widget tombol(StringmDART
 teks, VoidCallback aksi) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: aksi,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(teks,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w600)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF7B2FF7), Color(0xFF3B0A6D)],
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0.45,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                kolom('assets/images/foto1.jpg', true),
                kolom('assets/images/foto2.jpg', false),
                kolom('assets/images/foto3.jpg', true),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset('assets/images/logo.jpg',
                  width: 118, height: 118, fit: BoxFit.cover),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                tombol('G  Google Login', widget.onGoogle),
                const SizedBox(height: 14),
                tombol('Account Login', () {}),
                const SizedBox(height: 16),
                const Text(
                  'Dengan masuk, kamu menyetujui Perjanjian Pengguna dan Kebijakan Privasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
