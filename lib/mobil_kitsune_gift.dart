import 'package:flutter/material.dart';

class MobilKitsuneGift extends StatelessWidget {
  const MobilKitsuneGift({super.key});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Transform.translate(
          offset: Offset(-w * 0.02, 0),
          child: Image.asset(
            'assets/gift_animations/mobil_kitsune_transparan.webp',
            width: w * 1.04,
            fit: BoxFit.contain,
            gaplessPlayback: true,
                  filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
