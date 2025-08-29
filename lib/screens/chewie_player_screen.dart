import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Lưu ý: Bạn cần parse file VTT hoặc SRT thành list Subtitle
/// Ở đây là ví dụ đơn giản với WebVTT

class ChewiePlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String? subtitleUrl;

  const ChewiePlayerScreen({Key? key, required this.videoUrl, this.subtitleUrl})
    : super(key: key);

  @override
  State<ChewiePlayerScreen> createState() => _ChewiePlayerScreenState();
}

class _ChewiePlayerScreenState extends State<ChewiePlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  List<Subtitle> _subtitles = [];

  @override
  void initState() {
    super.initState();
    _setLandscapeMode();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.network(widget.videoUrl);
    await _videoPlayerController.initialize();

    if (widget.subtitleUrl != null) {
      _subtitles = await _loadSubtitlesFromUrl(widget.subtitleUrl!);
    }

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      showControlsOnInitialize: false,
      hideControlsTimer: const Duration(seconds: 3),
      subtitle: Subtitles(_subtitles),
      subtitleBuilder:
          (context, subtitle) => Container(
            padding: const EdgeInsets.all(10),
            child: Text(
              subtitle,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
      additionalOptions: (context) {
        return <OptionItem>[
          OptionItem(
            onTap: (BuildContext ctx) {
              _showSubtitleSelectionDialog(ctx);
            },
            iconData: Icons.subtitles,
            title: 'Phụ đề',
          ),
        ];
      },
    );

    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  Future<List<Subtitle>> _loadSubtitlesFromUrl(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return _parseWebVTT(response.body);
      }
    } catch (e) {
      print('Lỗi tải phụ đề: $e');
    }
    return [];
  }

  List<Subtitle> _parseWebVTT(String data) {
    final lines = const LineSplitter().convert(data);
    final List<Subtitle> subtitles = [];
    String? start;
    String? end;
    String text = '';

    for (final line in lines) {
      if (line.contains('-->')) {
        final times = line.split('-->');
        start = times[0].trim();
        end = times[1].trim();
        text = '';
      } else if (line.isEmpty) {
        if (start != null && end != null && text.isNotEmpty) {
          subtitles.add(
            Subtitle(
              index: subtitles.length,
              start: _parseTime(start),
              end: _parseTime(end),
              text: text.trim(),
            ),
          );
        }
        start = end = null;
        text = '';
      } else {
        text += '$line\n';
      }
    }

    return subtitles;
  }

  Duration _parseTime(String time) {
    final parts = time.split(':');
    final hours = int.parse(parts[0]);
    final minutes = int.parse(parts[1]);
    final secondsParts = parts[2].split('.');
    final seconds = int.parse(secondsParts[0]);
    final milliseconds = int.parse(secondsParts[1]);
    return Duration(
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      milliseconds: milliseconds,
    );
  }

  void _showSubtitleSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Chọn phụ đề'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  title: const Text('Tắt phụ đề'),
                  onTap: () {
                    _chewieController?.setSubtitle([]);
                    Navigator.pop(dialogContext);
                  },
                ),
                if (_subtitles.isNotEmpty)
                  ListTile(
                    title: const Text('Tiếng Việt'),
                    onTap: () {
                      _chewieController?.setSubtitle(_subtitles);
                      Navigator.pop(dialogContext);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _setLandscapeMode() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }

  void _resetOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child:
            _isInitialized && _chewieController != null
                ? Chewie(controller: _chewieController!)
                : const CircularProgressIndicator(),
      ),
    );
  }

  @override
  void dispose() {
    _resetOrientation();
    _chewieController?.dispose();
    _videoPlayerController.dispose();
    super.dispose();
  }
}
