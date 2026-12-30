import 'dart:math' as math;
import 'package:flutter/material.dart';

class GiftAnimationOverlay extends StatefulWidget {
  const GiftAnimationOverlay({
    super.key,
    required this.giftName,
    required this.senderName,
    this.duration = const Duration(seconds: 4),
  });

  final String giftName;
  final String senderName;
  final Duration duration;

  @override
  State<GiftAnimationOverlay> createState() => _GiftAnimationOverlayState();
}

class _GiftAnimationOverlayState extends State<GiftAnimationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  late final AnimationController _lifetime = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  String get _asset {
    final name = widget.giftName.toLowerCase();
    if (name.contains('sakura')) return 'assets/images/gift_sakura.webp';
    if (name.contains('torii')) return 'assets/images/gift_torii.webp';
    if (name.contains('bola api') && !name.contains('lucky')) return 'assets/images/gift_bola_api.webp';
    if (name.contains('bulan')) return 'assets/images/gift_bulan.webp';
    if (name.contains('lentera') && !name.contains('lucky')) return 'assets/images/gift_lentera.webp';
    if (name.contains('mobil')) return 'assets/gift_animations/gift_mobil_neon.webp';
    if (name.contains('kitsune') && !name.contains('sakura') && !name.contains('berlian')) return 'assets/gift_animations/gift_kitsune_neon.webp';
    if (name.contains('berlian')) return 'assets/gift_animations/gift_berlian_neon.webp';
    if (name.contains('bintang')) return 'assets/gift/bintang.webp';
    if (name.contains('hati')) return 'assets/gift/hati.webp';
    if (name.contains('istana')) return 'assets/gift/istana.webp';
    if (name.contains('kotak')) return 'assets/gift/kotak.webp';
    if (name.contains('kue')) return 'assets/gift/kue.webp';
    if (name.contains('lucky')) return name.contains('lonceng')?'assets/images/lucky_lonceng.webp':name.contains('lentera')?'assets/images/lucky_lentera.webp':name.contains('kipas')?'assets/images/lucky_kipas.webp':name.contains('bola')?'assets/images/lucky_bola_api.webp':name.contains('cincin')?'assets/images/lucky_cincin.webp':name.contains('tas')?'assets/images/lucky_tas.webp':name.contains('keranjang')?'assets/images/lucky_keranjang.webp':name.contains('rubah')?'assets/images/lucky_rubah.webp':'assets/gift/lucky.webp';
    if (name.contains('mahkota')) return 'assets/gift/mahkota.webp';
    if (name.contains('mawar')) return 'assets/gift/mawar.webp';
    if (name.contains('mobil')) return 'assets/gift/mobil.webp';
    return '';
  }

  @override
  void dispose() {
    _controller.dispose();
    _lifetime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
if(widget.giftName.toLowerCase().contains('lucky'))return IgnorePointer(child:Center(child:Image.asset(_asset,width:200,height:200,fit:BoxFit.contain)));
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_controller, _lifetime]),
        builder: (context, _) {
          final t = _lifetime.value;
          final opacity = t < .12
              ? (t / .12).clamp(0.0, 1.0)
              : t > .82
                  ? ((1 - t) / .18).clamp(0.0, 1.0)
                  : 1.0;
          final pulse = 1 + math.sin(_controller.value * math.pi * 2) * .07;

          return Opacity(
            opacity: opacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _GiftParticlesPainter(_controller.value),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(0, math.sin(_controller.value * math.pi * 2) * 18),
                        child: Transform.rotate(
                          angle: math.sin(_controller.value * math.pi * 2) * .10,
                          child: Transform.scale(
                            scale: .82 + pulse * .22,
                            child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.rotate(
                              angle: _controller.value * math.pi * 2,
                              child: Container(
                                width: 250,
                                height: 250,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFFFD76A),
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xAAFFB300),
                                      blurRadius: 30,
                                      spreadRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_asset.isNotEmpty)
                              Image.asset(
                                _asset,
                                width: 230,
                                height: 230,
                                fit: BoxFit.contain,
                              )
                            else
                              const Icon(
                                Icons.card_giftcard,
                                size: 130,
                                color: Color(0xFFFFD76A),
                              ),
                          ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${widget.senderName} mengirim',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(color: Colors.amber, blurRadius: 16),
                            Shadow(color: Colors.black, blurRadius: 5),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        widget.giftName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFFFD76A),
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(color: Colors.orange, blurRadius: 20),
                            Shadow(color: Colors.black, blurRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GiftParticlesPainter extends CustomPainter {
  const _GiftParticlesPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 42; i++) {
      final seed = i * 37.7;
      final x = seed * 13 % size.width;
      final y = (seed * 7 + progress * size.height) % size.height;
      final radius = 2.0 + (i % 4) * 1.5;

      paint.color = i.isEven
          ? const Color(0xFFFFD76A).withOpacity(.85)
          : const Color(0xFFFF8ACB).withOpacity(.8);

      canvas.drawCircle(
        Offset(x + math.sin(progress * 6.28 + i) * 12, y),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GiftParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
