import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Kitsune Sakura gift overlay using a 4x4 transparent sprite sheet.
///
/// Add to pubspec.yaml:
/// flutter:
///   assets:
///     - assets/gifts/kitsune_sakura.webp
///
/// The supplied PNG is a 4-column x 4-row sprite sheet (16 frames).
class KitsuneSakuraGift extends StatefulWidget {
  const KitsuneSakuraGift({
    super.key,
    this.senderName,
    this.giftName = 'Kitsune Sakura',
    this.duration = const Duration(seconds: 7),
    this.onFinished,
  });

  final String? senderName;
  final String giftName;
  final Duration duration;
  final VoidCallback? onFinished;

  @override
  State<KitsuneSakuraGift> createState() => _KitsuneSakuraGiftState();
}

class _KitsuneSakuraGiftState extends State<KitsuneSakuraGift>
    with TickerProviderStateMixin {
  late final AnimationController _frames = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  late final AnimationController _lifetime = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  ui.Image? _sheet;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    _lifetime.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onFinished?.call();
      }
    });

    final provider = const AssetImage('assets/gifts/kitsune_sakura.webp');
    _stream = provider.resolve(const ImageConfiguration());
    _listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      setState(() => _sheet = info.image);
    });
    _stream!.addListener(_listener!);
  }

  @override
  void dispose() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _frames.dispose();
    _lifetime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_frames, _lifetime]),
        builder: (context, _) {
          final frame = (_frames.value * 16).floor().clamp(0, 15);
          final t = _lifetime.value;
          final opacity = t < .12
              ? (t / .12).clamp(0.0, 1.0)
              : t > .82
                  ? ((1 - t) / .18).clamp(0.0, 1.0)
                  : 1.0;
          final bob = math.sin(_frames.value * math.pi * 4) * 7.0;

          return Opacity(
            opacity: opacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _SakuraParticlesPainter(_frames.value)),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, bob),
                    child: SizedBox(
                      width: MediaQuery.sizeOf(context).width * .94,
                      height: MediaQuery.sizeOf(context).height * .66,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _MagicRing(progress: _frames.value),
                          if (_sheet != null)
                            CustomPaint(
                              size: Size.infinite,
                              painter: _SpriteSheetPainter(
                                image: _sheet!,
                                frame: frame,
                              ),
                            )
                          else
                            const CircularProgressIndicator(),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 66,
                  left: 16,
                  right: 16,
                  child: Text(
                    widget.senderName == null
                        ? widget.giftName
                        : '${widget.senderName} mengirim ${widget.giftName}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(color: Color(0xFFFF66CC), blurRadius: 16),
                        Shadow(color: Colors.black87, blurRadius: 5),
                      ],
                    ),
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

class _SpriteSheetPainter extends CustomPainter {
  const _SpriteSheetPainter({required this.image, required this.frame});

  final ui.Image image;
  final int frame;

  @override
  void paint(Canvas canvas, Size size) {
    const columns = 4;
    const rows = 4;
    final cellWidth = image.width / columns;
    final cellHeight = image.height / rows;
    final column = frame % columns;
    final row = frame ~/ columns;

    final source = Rect.fromLTWH(
      column * cellWidth,
      row * cellHeight,
      cellWidth,
      cellHeight,
    );

    final aspect = cellWidth / cellHeight;
    var drawWidth = size.width;
    var drawHeight = drawWidth / aspect;
    if (drawHeight > size.height) {
      drawHeight = size.height;
      drawWidth = drawHeight * aspect;
    }
    final destination = Rect.fromLTWH(
      (size.width - drawWidth) / 2,
      (size.height - drawHeight) / 2,
      drawWidth,
      drawHeight,
    );

    final paint = Paint()..filterQuality = FilterQuality.high;
    canvas.drawImageRect(image, source, destination, paint);
  }

  @override
  bool shouldRepaint(covariant _SpriteSheetPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.frame != frame;
}

class _MagicRing extends StatelessWidget {
  const _MagicRing({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: progress * math.pi * 2,
      child: Container(
        width: 230,
        height: 230,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFFFC5F0).withOpacity(.65),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF69D2).withOpacity(.28),
              blurRadius: 28,
              spreadRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _SakuraParticlesPainter extends CustomPainter {
  const _SakuraParticlesPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 34; i++) {
      final seed = i * 37.7;
      final x = seed * 13 % size.width;
      final y = (seed * 7 + progress * size.height * (.55 + (i % 4) * .12))
          % size.height;
      final radius = 2.0 + (i % 4) * 1.1;
      paint.color = const Color(0xFFFFD6F0).withOpacity(.78);

      canvas.save();
      canvas.translate(x + math.sin(progress * 8 + i) * 10, y);
      canvas.rotate(progress * 5 + i);
      final petal = Path()
        ..moveTo(0, -radius * 1.8)
        ..quadraticBezierTo(radius * 2.2, -radius * .4, 0, radius * 1.8)
        ..quadraticBezierTo(-radius * 2.2, -radius * .4, 0, -radius * 1.8);
      canvas.drawPath(petal, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SakuraParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
