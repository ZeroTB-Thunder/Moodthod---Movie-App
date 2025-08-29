import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class FlipVideoCard extends StatefulWidget {
  final String imagePath; // URL hoặc asset
  final String? videoPath; // fallback video
  final String? youTubeKey; // trailer YouTube

  const FlipVideoCard({
    super.key,
    required this.imagePath,
    this.videoPath,
    this.youTubeKey,
  });

  @override
  State<FlipVideoCard> createState() => _FlipVideoCardState();
}

class _FlipVideoCardState extends State<FlipVideoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _animation;

  VideoPlayerController? _videoController;
  YoutubePlayerController? _ytController;

  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: pi).animate(_flipController);

    if (widget.youTubeKey != null && widget.youTubeKey!.isNotEmpty) {
      _ytController = YoutubePlayerController(
        initialVideoId: widget.youTubeKey!,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          disableDragSeek: false,
          forceHD: false,
        ),
      );
    } else if (widget.videoPath != null && widget.videoPath!.isNotEmpty) {
      if (widget.videoPath!.startsWith('http')) {
        _videoController = VideoPlayerController.network(widget.videoPath!);
      } else {
        _videoController = VideoPlayerController.asset(widget.videoPath!);
      }
      _videoController!..initialize().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    _videoController?.dispose();
    _ytController?.dispose();
    super.dispose();
  }

  void _toggleCard() {
    if (_isFront) {
      _flipController.forward();
      _playBack();
    } else {
      _flipController.reverse();
      _pauseBack();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  void _playBack() {
    if (_ytController != null) {
      _ytController!.play();
    } else if (_videoController != null) {
      _videoController!.play();
    }
  }

  void _pauseBack() {
    if (_ytController != null) {
      _ytController!.pause();
    } else if (_videoController != null) {
      _videoController!.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _toggleCard,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final isFrontVisible = _animation.value < pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_animation.value),
            child: isFrontVisible
                ? _buildFront()
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _buildBack(),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    final isNetwork = widget.imagePath.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          isNetwork
              ? Image.network(widget.imagePath, fit: BoxFit.cover)
              : Image.asset(widget.imagePath, fit: BoxFit.cover),
          // Indicator nếu có trailer
          if (widget.youTubeKey != null)
            const Positioned(
              bottom: 8,
              left: 8,
              child: Icon(Icons.play_circle_fill, color: Colors.redAccent, size: 30),
            ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            if (_ytController != null)
              YoutubePlayerBuilder(
                player: YoutubePlayer(controller: _ytController!),
                builder: (context, player) {
                  return Center(child: player);
                },
              )
            else if (_videoController != null && _videoController!.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                ),
              )
            else
              const Center(child: CircularProgressIndicator()),
            // overlay play icon nếu đang pause
            if ((_videoController != null && !_videoController!.value.isPlaying) ||
                (_ytController != null && !_ytController!.value.isPlaying))
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.play_arrow, color: Colors.white70),
              ),
          ],
        ),
      ),
    );
  }
}
