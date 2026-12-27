import 'dart:math';
import 'package:flutter/material.dart';

class JackpotHidup extends StatefulWidget {
  final int jumlah;
  final String nama;
  final String foto;
  const JackpotHidup({super.key, required this.jumlah, this.nama = '', this.foto = ''});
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
    final bw = lebar * 0.92;
    return IgnorePointer(
      child: Stack(alignment: Alignment.center, children: [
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
        }, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(alignment: Alignment.topCenter, children: [
            Image.asset('assets/images/jackpot_super.webp', width: bw, fit: BoxFit.contain),
            Positioned.fill(child: AnimatedBuilder(animation: sapu, builder: (_, __) {
              final x = -1.2 + sapu.value * 2.4;
              return ClipRect(child: Align(alignment: Alignment(x, 0), child: Transform.rotate(angle: 0.5, child: Container(width: 55, height: 460, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Color(0x55FFFFFF), Colors.transparent]))))));
            })),
            // foto pemenang, di bawah dagu rubah
            Positioned(top: bw * 0.30, child: Container(
              width: bw * 0.20, height: bw * 0.20,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFFC24B), width: 4), gradient: const LinearGradient(colors: [Color(0xFFFF5FA2), Color(0xFF7B2FF7)]), boxShadow: const [BoxShadow(color: Color(0xAAFFB300), blurRadius: 18)]),
              child: widget.foto.startsWith('http')
                  ? ClipOval(child: Image.network(widget.foto, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(widget.nama.isEmpty ? 'K' : widget.nama[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)))))
                  : Center(child: Text(widget.nama.isEmpty ? 'K' : widget.nama[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900))),
            )),
          ]),
          if (widget.nama.isNotEmpty) Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF7B2FF7), Color(0xFF4A148C)]), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFFC24B), width: 1.5)),
            child: Text('✦ ${widget.nama} ✦', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: widget.jumlah),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOut,
            builder: (_, v, __) => Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('WIN ', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
              const Icon(Icons.diamond, color: Color(0xFF4DD8FF), size: 27),
              Text(' ${fmt(v)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
            ]),
          ),
        ])),
      ]),
    );
  }
}
