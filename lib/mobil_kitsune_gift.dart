import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MobilKitsuneGift extends StatefulWidget {
  const MobilKitsuneGift({super.key});

  @override
  State<MobilKitsuneGift> createState() => _MobilKitsuneGiftState();
}

class _MobilKitsuneGiftState extends State<MobilKitsuneGift> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/gift_animations/kitsune_gift_epic_audio.mp4',
    );
    _controller.addListener(_videoListener);
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(false);
      await _controller.setVolume(1.0);

      if (!mounted) return;
      setState(() => _ready = true);
      await _controller.play();
    } catch (e) {
      debugPrint('[KITSUNE MOBIL] Video gagal: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _videoListener() {
    if (_controller.value.hasError) {
      debugPrint('[KITSUNE MOBIL] ${_controller.value.errorDescription}');
    }

    if (_controller.value.isCompleted && !_finished && mounted) {
      setState(() => _finished = true);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return const SizedBox.shrink();

    if (_failed) {
      return const SizedBox.shrink();
    }

    if (!_ready) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final videoWidth = screenWidth * 0.82;

    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.92, end: 1.0),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: SizedBox(
            width: videoWidth,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
