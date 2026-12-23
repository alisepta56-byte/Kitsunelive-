import 'package:flutter/material.dart';

class MobilKitsuneGift extends StatelessWidget {
  const MobilKitsuneGift({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.82, end: 1.0),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Image.asset(
            'assets/gift_animations/gift_mobil_kitsune_cinematic.gif',
            width: MediaQuery.sizeOf(context).width * 0.98,
            height: 240,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
