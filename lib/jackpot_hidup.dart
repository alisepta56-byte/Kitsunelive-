import 'dart:math';
import 'package:flutter/material.dart';

class JackpotHidup extends StatefulWidget {
  final int jumlah;
  final String gambar;
  const JackpotHidup({super.key, required this.jumlah, this.gambar = 'assets/images/jackpot_super.png'});
  @override
  State<JackpotHidup> createState() => _JackpotHidupState();
}

class _JackpotHidupState extends State<JackpotHidup> with TickerProviderStateMixin {
  late final AnimationController masuk = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..forward();
  late final AnimationController goyang = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  late final AnimationController jatuh = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..repeat();
  late final AnimationController sapu = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  final rnd = Random(7);
  late final partikel = List.generate(34, (_) => [rnd.nextDouble(), rnd.nextDouble(), 0.6 + rnd.nextDouble() * 0.9, rnd.nextBool() ? 1.0 : 0.0]);

  @override
  void dispose() { masuk.dispose(); goyang.dispose(); jatuh.dispose(); sapu.dispose(); super.dispose(); }

  String fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;
    return IgnorePointer(
      child: Stack(alignment: Alignment.center, children: [
        // koin + sakura jatuh
        Positioned.fill(child: AnimatedBuilder(animation: jatuh, builder: (_, __) {
          return Stack(children: partikel.map((p) {
            final t = (jatuh.value * p[2] + p[1]) % 1.0;
            final koin = p[3] == 1.0;
            return Positioned(
              left: p[0] * lebar + sin(t * 12 + p[1] * 9) * 14,
              top: -30 + t * (MediaQuery.of(context).size.height * 0.75),
              child: Transform.rotate(
                angle: t * 6.28,
                child: koin
                    ? Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFFFC93C), border: Border.all(color: const Color(0xFFB8860B), width: 2)))
                    : Container(width: 15, height: 10, decoration: const BoxDecoration(color: Color(0xFFFF9EC4), borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomRight: Radius.circular(10)))),
              ),
            );
          }).toList());
        })),
        // banner membal + goyang + glow
        AnimatedBuilder(animation: Listenable.merge([masuk, goyang]), builder: (_, child) {
          final skalaMasuk = 0.3 + 0.7 * Curves.elasticOut.transform(masuk.value);
          final napas = 1 + sin(goyang.value * pi) * 0.025;
          return Transform.rotate(
            angle: sin(goyang.value * pi * 2) * 0.02,
            child: Transform.scale(
              scale: skalaMasuk * napas,
              child: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color.fromRGBO(255, 190, 40, 0.35 + goyang.value * 0.3), blurRadius: 60 + goyang.value * 50, spreadRadius: 6)]),
                child: child,
              ),
            ),
          );
        }, child: Stack(alignment: Alignment.center, children: [
          Image.asset(widget.gambar, width: lebar * 0.96, fit: BoxFit.contain),
          // kilau menyapu
          Positioned.fill(child: AnimatedBuilder(animation: sapu, builder: (_, __) {
            final x = -1.2 + sapu.value * 2.4;
            return ClipRect(child: Align(alignment: Alignment(x, 0), child: Transform.rotate(angle: 0.5, child: Container(width: 55, height: 420, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Color(0x66FFFFFF), Colors.transparent]))))));
          })),
          // angka WIN ngitung naik
          Positioned(bottom: lebar * 0.055, child: TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: widget.jumlah),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOut,
            builder: (_, v, __) => Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('WIN ', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
              const Icon(Icons.diamond, color: Color(0xFF4DD8FF), size: 26),
              Text(' ${fmt(v)}', style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
            ]),
          )),
        ])),
      ]),
    );
  }
}
