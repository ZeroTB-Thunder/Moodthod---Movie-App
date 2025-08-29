import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'movie_database_helper.dart';

class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final Map<int, bool> _downloadingStatus = {};
  final List<String> _supportedFormats = ['.mp4', '.mov', '.m4v', '.mkv', '.webm'];
  final Map<int, http.Client> _activeClients = {};
  final Map<int, String> _activeFilePaths = {}; // Track file paths for active downloads
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    // Cancel all active downloads
    for (final client in _activeClients.values) {
      client.close();
    }
    _activeClients.clear();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red[800] : Colors.blueGrey[800],
      ),
    );
  }

  Future<void> _startDownload(Map<String, dynamic> item) async {
    final id = await _dbHelper.insertDownload(item);
    if (id == 0) {
      _showMessage('Failed to start download', isError: true);
      return;
    }

    setState(() => _downloadingStatus[id] = true);
    
    // Get download directory
    final directory = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${item['title'].replaceAll(RegExp(r'[^\w\s]'), '')}.mp4';
    final filePath = '${directory.path}/$fileName';
    _activeFilePaths[id] = filePath; // Store the file path for active download

    final client = http.Client();
    _activeClients[id] = client;

    try {
      await _dbHelper.updateProgress(id, 0.01); // Start with 1%
      
      final uri = Uri.parse(item['videoUrl']);
      final response = await client.send(http.Request('GET', uri))
        .timeout(const Duration(minutes: 10));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final contentLength = response.contentLength ?? 0;
      final file = File(filePath);
      final sink = file.openWrite();
      int bytesDownloaded = 0;
      int lastUpdate = 0;

      // Process stream incrementally
      await response.stream.listen(
        (List<int> chunk) {
          bytesDownloaded += chunk.length;
          sink.add(chunk); // Write immediately to file
          
          // Update progress every 5% or 100KB
          final progress = contentLength > 0 
            ? bytesDownloaded / contentLength 
            : 0.0;
          
          if (bytesDownloaded - lastUpdate > 100 * 1024 || 
              progress - (lastUpdate / contentLength) > 0.05) {
            lastUpdate = bytesDownloaded;
            if (!_isDisposed && mounted) {
              _dbHelper.updateProgress(id, progress);
              setState(() {}); // Trigger rebuild to update progress bar
            }
          }
        },
        onDone: () async {
          await sink.close();
          if (!_isDisposed && mounted) {
            await _dbHelper.updateProgress(id, 1.0);
            await _dbHelper.completeDownload(id, filePath);
            _showMessage('Download completed!');
            setState(() {
              _downloadingStatus.remove(id);
              _activeFilePaths.remove(id);
            });
          }
        },
        onError: (e) {
          sink.close();
          throw e;
        },
        cancelOnError: true,
      ).asFuture();

    } catch (e) {
      // Cleanup failed download
      try {
        if (filePath != null && await File(filePath).exists()) {
          await File(filePath).delete();
        }
        await _dbHelper.deleteDownload(id);
      } catch (e) {
        print('Cleanup error: $e');
      }
      
      if (!_isDisposed && mounted) {
        _showMessage('Download failed: ${e.toString().split(':')[0]}', isError: true);
        setState(() {
          _downloadingStatus.remove(id);
          _activeFilePaths.remove(id);
        });
      }
    } finally {
      client.close();
      _activeClients.remove(id);
    }
  }

  Future<void> _deleteDownload(int id, {String? filePath}) async {
    try {
      if (filePath != null) {
        final file = File(filePath);
        if (await file.exists()) await file.delete();
      }
      await _dbHelper.deleteDownload(id);
      if (!_isDisposed && mounted) {
        _showMessage('Download deleted');
      }
    } catch (e) {
      if (!_isDisposed && mounted) {
        _showMessage('Error deleting: $e', isError: true);
      }
    }
  }

  Future<void> _showMovieSelectionDialog() async {
    final availableMovies = [
      {
        'title': 'Tình cha con',
        'type': 'Truyền hình',
        'episode': 'Tập 3',
        'size': '',
        'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      },
      {
        'title': 'Siêu nhiên',
        'type': 'Truyền hình',
        'episode': 'Tập 2',
        'size': '',
        'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      },
      {
        'title': 'For Bigger Blazes',
        'type': 'Phim ngắn',
        'episode': '',
        'size': '',
        'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      },
    ];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Select Content',
          style: TextStyle(color: Colors.white),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: availableMovies.length,
            itemBuilder: (context, index) {
              final movie = availableMovies[index];
              return ListTile(
                title: Text(
                  movie['title']!,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  '${movie['type']}${(movie['episode'] as String).isNotEmpty ? ' | ${movie['episode']}' : ''} | ${movie['size']}',
                  style: TextStyle(color: Colors.grey[400]),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _startDownload(movie);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isValidVideo(String path) {
    final extension = '.${path.toLowerCase().split('.').last}';
    return _supportedFormats.contains(extension);
  }

  Future<void> _playVideo(String filePath) async {
    final file = File(filePath);
    
    if (!await file.exists()) {
      _showMessage('Video file not found', isError: true);
      return;
    }
    
    final fileSize = await file.length();
    if (fileSize == 0) {
      _showMessage('Video file is empty', isError: true);
      return;
    }
    
    if (!_isValidVideo(filePath)) {
      _showMessage('Unsupported video format', isError: true);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(filePath: filePath),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: Colors.blueGrey[400],
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadItem(Map<String, dynamic> item) {
    final id = item[DatabaseHelper.columnId] as int;
    final title = item[DatabaseHelper.columnTitle] as String;
    final type = item[DatabaseHelper.columnType] as String;
    final episode = item[DatabaseHelper.columnEpisode] as String?;
    final progress = item[DatabaseHelper.columnProgress] as double;
    final downloaded = item[DatabaseHelper.columnDownloaded] == 1;
    final filePath = item[DatabaseHelper.columnFilePath] as String?;
    final isDownloading = _downloadingStatus[id] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isDownloading)
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () async {
                      // Cancel the download
                      setState(() => _downloadingStatus.remove(id));
                      _activeClients[id]?.close();
                      _activeClients.remove(id);
                      // Delete the partial file and database entry
                      final filePath = _activeFilePaths.remove(id);
                      if (filePath != null) {
                        final file = File(filePath);
                        if (await file.exists()) await file.delete();
                      }
                      await _dbHelper.deleteDownload(id);
                    },
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (downloaded && filePath != null)
                        IconButton(
                          icon: const Icon(Icons.play_arrow, color: Colors.green),
                          onPressed: () => _playVideo(filePath),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteDownload(id, filePath: filePath),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('$type${episode?.isNotEmpty == true ? ' • $episode' : ''} • ${downloaded ? 'COMPLETED' : 'DOWNLOADING'}'),
            if (isDownloading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text('${(progress * 100).toStringAsFixed(0)}%'),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: scaffoldMessengerKey,
      child: Scaffold(
        backgroundColor: const Color(0xFF222222),
        appBar: AppBar(
          title: const Text('Downloads', style: TextStyle(color: Colors.blueGrey)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.blueGrey),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Active Downloads'),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _dbHelper.getActiveDownloads(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return _buildEmptyState('Error loading downloads');
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.data!.isEmpty) return _buildEmptyState('No active downloads');
                  return Column(children: snapshot.data!.map(_buildDownloadItem).toList());
                },
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Completed Downloads'),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _dbHelper.getCompletedDownloads(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return _buildEmptyState('Error loading downloads');
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.data!.isEmpty) return _buildEmptyState('No completed downloads');
                  return Column(children: snapshot.data!.map(_buildDownloadItem).toList());
                },
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blueAccent,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: _showMovieSelectionDialog,
        ),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final String filePath;

  const VideoPlayerScreen({Key? key, required this.filePath}) : super(key: key);

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isMuted = false;
  bool _showControls = true;
  bool _isInitialized = false;
  String? _errorMessage;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  void _initializePlayer() {
    _controller = VideoPlayerController.file(File(widget.filePath));
    _initializeVideoPlayerFuture = _controller.initialize().then((_) {
      if (!_isDisposed) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
        _isPlaying = true;
      }
    }).catchError((error) {
      if (!_isDisposed) {
        setState(() {
          _errorMessage = "Failed to initialize video player:\n${error.toString().split(':')[0]}";
        });
      }
    });

    _controller.addListener(() {
      if (!_isDisposed && _controller.value.isPlaying != _isPlaying) {
        setState(() {
          _isPlaying = _controller.value.isPlaying;
        });
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  void _toggleControls() {
    if (_isInitialized && !_isDisposed) {
      setState(() {
        _showControls = !_showControls;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 20),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey[800],
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Go Back', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              )
            else
              Center(
                child: FutureBuilder(
                  future: _initializeVideoPlayerFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      if (_isInitialized) {
                        return AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        );
                      } else {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                    } else {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                  },
                ),
              ),
            if (_showControls && _isInitialized && _errorMessage == null)
              Positioned.fill(
                child: Stack(
                  children: [
                    Positioned(
                      top: 40,
                      left: 16,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            colors: const VideoProgressColors(
                              playedColor: Colors.red,
                              bufferedColor: Colors.grey,
                              backgroundColor: Colors.white24,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        _isPlaying ? Icons.pause : Icons.play_arrow,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        if (!_isDisposed) {
                                          setState(() {
                                            if (_isPlaying) {
                                              _controller.pause();
                                            } else {
                                              _controller.play();
                                            }
                                            _isPlaying = !_isPlaying;
                                          });
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        _isMuted ? Icons.volume_off : Icons.volume_up,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        if (!_isDisposed) {
                                          setState(() {
                                            _isMuted = !_isMuted;
                                            _controller.setVolume(_isMuted ? 0 : 1);
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                Text(
                                  '${_controller.value.position.toString().split('.')[0].padLeft(8, '0')} / ${_controller.value.duration.toString().split('.')[0].padLeft(8, '0')}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}