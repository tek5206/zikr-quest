import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Tam ekranı kaplayan, sessiz ve sonsuz döngüde oynayan bir arka plan
/// videosu + üzerinde okunabilirlik için koyu bir gradient (scrim).
///
/// [assetPath] (örn. "assets/videos/estagfirullah.mp4") henüz projeye
/// eklenmemişse veya oynatma başarısız olursa, uygulama ÇÖKMEZ: bunun
/// yerine [fallbackGradient] ile düz/gradient bir arka plana düşer.
class VideoBackground extends StatefulWidget {
  final String assetPath;
  final List<Color> fallbackGradient;
  final Widget child;

  const VideoBackground({
    super.key,
    required this.assetPath,
    required this.fallbackGradient,
    required this.child,
  });

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset(
      'assets/videos/${widget.assetPath}',
    );
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // Video dosyası henüz eklenmedi / bozuk: sessizce gradient'e düş.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_ready && !_failed && _controller != null)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.fallbackGradient,
              ),
            ),
          ),
        // Okunabilirlik için üstten/alttan koyulaştırma.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black45,
                Colors.transparent,
                Colors.transparent,
                Colors.black54,
              ],
              stops: [0.0, 0.25, 0.6, 1.0],
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
