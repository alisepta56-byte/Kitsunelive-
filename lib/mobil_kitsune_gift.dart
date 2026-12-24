import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MobilKitsuneGift extends StatefulWidget {
  const MobilKitsuneGift({super.key});
  @override
  State<MobilKitsuneGift> createState() => _MobilKitsuneGiftState();
}

class _MobilKitsuneGiftState extends State<MobilKitsuneGift> {
  Uint8List? bytes;
  @override
  void initState() {
    super.initState();
    rootBundle
        .load('assets/gift_animations/mobil_kitsune_transparan.webp')
        .then((d) {
      if (mounted) setState(() => bytes = d.buffer.asUint8List());
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (bytes == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Transform.translate(
          offset: Offset(-w * 0.02, 0),
          child: Image.memory(
            bytes!,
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
