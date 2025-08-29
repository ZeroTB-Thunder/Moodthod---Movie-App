import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/episode_item.dart'; // Đảm bảo import đúng đường dẫn

class SubtitleEntry {
  final Duration start;
  final Duration end;
  final String text;
  SubtitleEntry(this.start, this.end, this.text);
}


class PlayerScreenWithSubtitles extends StatefulWidget {
  final List<EpisodeItem> playlist;
  final int startIndex;

  const PlayerScreenWithSubtitles({
    super.key,
    required this.playlist,
    this.startIndex = 0,
  });

  factory PlayerScreenWithSubtitles.single({
    required String videoUrl,
    required String title,
    required Map<String, String> subtitles,
    required String id,
  }) {
    return PlayerScreenWithSubtitles(
      playlist: [EpisodeItem(videoUrl: videoUrl, title: title, subtitles: subtitles, id: id)],
      startIndex: 0,
    );
  }

  @override
  State<PlayerScreenWithSubtitles> createState() => _PlayerScreenWithSubtitlesState();
}

class _PlayerScreenWithSubtitlesState extends State<PlayerScreenWithSubtitles> {
  late VideoPlayerController _controller;
  bool _showControls = true;
  Timer? _hideTimer;
  bool _isFullScreen = false;

  String _currentLang = '';
  List<SubtitleEntry> _subs = [];

  late int _index;
  late EpisodeItem _currentEpisode;

  Timer? _progressSaver;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _index = widget.startIndex.clamp(0, widget.playlist.length - 1);
    _currentEpisode = widget.playlist[_index];
    _currentLang = _currentEpisode.subtitles.containsKey('vi') ? 'vi' : _currentEpisode.subtitles.keys.first;
    _initControllerAndResume();
  }

  Future<void> _initControllerAndResume() async {
    _controller = VideoPlayerController.asset(_currentEpisode.videoUrl);
    await _controller.initialize();

    final saved = await _loadSavedPosition(_currentEpisode);
    if (saved != null) {
      await _controller.seekTo(saved);
    }

    setState(() {});
    _controller.play();
    _startHideTimer();
    _controller.addListener(_videoListener);
    if (_currentLang.isNotEmpty) await _loadSubtitle(_currentLang);

    _progressSaver = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_controller.value.isInitialized) {
        _saveProgress(_currentEpisode, _controller.value.position);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_watched', _currentEpisode.id);
  }

  void _videoListener() {
    if (!mounted) return;
    setState(() {});
    final ended = _controller.value.isInitialized &&
        _controller.value.position >= _controller.value.duration &&
        !_controller.value.isPlaying;
    if (ended) {
      _playNext();
    }
  }

  Future<void> _playNext() async {
    final next = _index + 1;
    if (next >= widget.playlist.length) return;
    _index = next;
    _currentEpisode = widget.playlist[_index];
    _currentLang = _currentEpisode.subtitles.containsKey('vi') ? 'vi' : _currentEpisode.subtitles.keys.first;
    _controller.removeListener(_videoListener);
    await _controller.pause();
    await _controller.dispose();
    _subs = [];
    await _initControllerAndResume();
  }

  Future<void> _loadSubtitle(String lang) async {
    final path = _currentEpisode.subtitles[lang];
    if (path == null) return;
    try {
      final content = await rootBundle.loadString(path);
      _subs = _parseSrt(content);
    } catch (_) {
      print('Failed to load subtitle from asset: $path');
    }
  }

  List<SubtitleEntry> _parseSrt(String content) {
    final lines = content.replaceAll('\r', '').split('\n');
    final entries = <SubtitleEntry>[];
    final buffer = StringBuffer();
    Duration? start;
    Duration? end;

    Duration parseTime(String t) {
      t = t.trim().replaceAll(',', '.');
      final parts = t.split(':');
      final seconds = double.parse(parts.last);
      final minutes = int.parse(parts[parts.length - 2]);
      final hours = parts.length > 2 ? int.parse(parts[0]) : 0;
      return Duration(hours: hours, minutes: minutes, milliseconds: (seconds * 1000).round());
    }

    for (final line in lines) {
      if (line.isEmpty) {
        if (start != null && end != null && buffer.isNotEmpty) {
          entries.add(SubtitleEntry(start, end, buffer.toString().trim()));
        }
        start = null;
        end = null;
        buffer.clear();
      } else if (line.contains('-->')) {
        final parts = line.split('-->');
        start = parseTime(parts[0]);
        end = parseTime(parts[1]);
      } else if (int.tryParse(line.trim()) == null) {
        buffer.writeln(line);
      }
    }
    if (start != null && end != null && buffer.isNotEmpty) {
      entries.add(SubtitleEntry(start, end, buffer.toString().trim()));
    }
    return entries;
  }

  String _currentSubtitleText() {
    if (!_controller.value.isInitialized) return '';
    final pos = _controller.value.position;
    for (final e in _subs) {
      if (pos >= e.start && pos <= e.end) return e.text;
    }
    return '';
  }
  
  // FIX: Sửa lại cách lưu và load tiến độ
  Future<void> _saveProgress(EpisodeItem ep, Duration pos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('progress_${ep.id}', pos.inMilliseconds);
    await prefs.setString('last_watched', ep.id);
  }
  
  Future<Duration?> _loadSavedPosition(EpisodeItem ep) async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt('progress_${ep.id}');
    if (ms != null) {
      return Duration(milliseconds: ms);
    }
    return null;
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      setState(() {
        _showControls = false;
      });
    });
  }

  void _togglePlayPause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    _startHideTimer();
  }

  void _seekForward(Duration duration) {
    if (_controller.value.isInitialized) {
      _controller.seekTo(_controller.value.position + duration);
    }
  }

  void _seekBackward(Duration duration) {
    if (_controller.value.isInitialized) {
      _controller.seekTo(_controller.value.position - duration);
    }
  }

  void _toggleFullScreen() {
    setState(() => _isFullScreen = !_isFullScreen);
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  void dispose() {
    _progressSaver?.cancel();
    _hideTimer?.cancel();
    _controller.removeListener(_videoListener);
    _controller.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = d.inHours;
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    if (hours > 0) return '${twoDigits(hours)}:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final initialized = _controller.value.isInitialized;
    final subtitleText = _currentSubtitleText();
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            setState(() {
              _showControls = !_showControls;
              if (_showControls) {
                _startHideTimer();
              } else {
                _hideTimer?.cancel();
              }
            });
          },
          onDoubleTapDown: (details) {
            final screenWidth = MediaQuery.of(context).size.width;
            if (details.globalPosition.dx < screenWidth / 2) {
              _seekBackward(const Duration(seconds: 10));
            } else {
              _seekForward(const Duration(seconds: 10));
            }
          },
          child: Stack(
            children: [
              // video
              Center(
                child: initialized
                    ? AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      )
                    : const CircularProgressIndicator(),
              ),

              // top bar
              if (_showControls)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            _currentEpisode.title,
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_currentEpisode.subtitles.isNotEmpty)
                          PopupMenuButton<String>(
                            initialValue: _currentLang,
                            onSelected: (lang) async {
                              setState(() {
                                _currentLang = lang;
                                _subs = [];
                              });
                              await _loadSubtitle(lang);
                            },
                            itemBuilder: (_) => _currentEpisode.subtitles.keys
                                .map((k) => PopupMenuItem(
                                      value: k,
                                      child: Text(k.toUpperCase()),
                                    ))
                                .toList(),
                            icon: const Icon(Icons.language, color: Colors.white),
                          ),
                          IconButton(
                            icon: Icon(
                              _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                              color: Colors.white,
                            ),
                            onPressed: _toggleFullScreen,
                          ),
                      ],
                    ),
                  ),
                ),

              // bottom controls
              if (_showControls)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black54,
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // progress
                        Row(
                          children: [
                            Text(
                              initialized ? _formatDuration(_controller.value.position) : '00:00',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                            Expanded(
                              child: Slider(
                                min: 0,
                                max: initialized ? _controller.value.duration.inMilliseconds.toDouble() : 1,
                                value: initialized
                                    ? _controller.value.position.inMilliseconds
                                        .clamp(0, _controller.value.duration.inMilliseconds)
                                        .toDouble()
                                    : 0,
                                onChanged: (v) {
                                  if (!initialized) return;
                                  _controller.seekTo(Duration(milliseconds: v.toInt()));
                                },
                              ),
                            ),
                            Text(
                              initialized ? _formatDuration(_controller.value.duration) : '00:00',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ],
                        ),
                        // play/pause + info
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () => _seekBackward(const Duration(seconds: 10)),
                              icon: const Icon(Icons.replay_10, size: 32, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: _togglePlayPause,
                              icon: Icon(
                                _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                                size: 48,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: () => _seekForward(const Duration(seconds: 10)),
                              icon: const Icon(Icons.forward_10, size: 32, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // subtitle overlay
              Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: Text(
                  subtitleText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// extension helper nếu _currentEpisode không có method episodeNumberString
extension on EpisodeItem {
  String get positionKey => 'progress_$id';
}