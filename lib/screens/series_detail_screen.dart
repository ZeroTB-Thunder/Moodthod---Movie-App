import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/series_provider.dart';
import '../data/models/series.dart'; 
import '../data/models/person.dart';
import '../services/media_service.dart';
import '../screens/player_screen_with_subs.dart';
import '../data/models/episode_item.dart';

class SeriesDetailScreen extends StatefulWidget {
  final int seriesId;
  final String seriesName;
  const SeriesDetailScreen({
    super.key,
    required this.seriesId,
    required this.seriesName,
  });

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  final MediaService _seriesService = MediaService();
  late Future<Map<String, dynamic>> _seriesDetailAndCreditsFuture;

  Future<Map<String, dynamic>> _fetchSeriesData() async {
    final detail = await _seriesService.fetchSeriesDetail(widget.seriesId);
    final credits = await _seriesService.fetchSeriesCredits(widget.seriesId);
    return {'detail': detail, 'credits': credits};
  }

  Widget _buildPersonWidget(Person person) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: person.profilePath != null
                ? NetworkImage('https://image.tmdb.org/t/p/w200${person.profilePath}')
                : null,
            child: person.profilePath == null
                ? const Icon(Icons.person, size: 40, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            person.job ?? person.character ?? '',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _seriesDetailAndCreditsFuture = _fetchSeriesData();
    Future.microtask(() {
      context.read<SeriesProvider>().loadSeriesSeasons(widget.seriesId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SeriesProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.seriesName),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _seriesDetailAndCreditsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Không tìm thấy dữ liệu',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final detail = snapshot.data!['detail'];
          final creditsData = snapshot.data!['credits'];

          final List<Person> cast = (creditsData['cast'] as List)
              .map((json) => Person.fromJson(json))
              .toList();
          final List<Person> crew = (creditsData['crew'] as List)
              .map((json) => Person.fromJson(json))
              .toList();
          final List<Person> directors =
              crew.where((p) => p.job == 'Director').toList();
          final List<Person> castAndCrew = [...directors, ...cast];

          // Bọc toàn bộ body bằng SingleChildScrollView để xử lý cuộn
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hình ảnh poster
                if (detail['poster_path'] != null)
                  Image.network(
                    'https://image.tmdb.org/t/p/w500${detail['poster_path']}',
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tên series
                      Text(
                        detail['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Thông tin chi tiết
                      Row(
                        children: [
                          if (detail['vote_average'] != null)
                            Text(
                              'Rate ${detail['vote_average'].toStringAsFixed(1)}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          const SizedBox(width: 8),
                          if (detail['first_air_date'] != null)
                            _buildInfoTag(
                              detail['first_air_date'].toString().substring(0, 4),
                            ),
                          const SizedBox(width: 8),
                          _buildInfoTag('T13'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Thông tin đạo diễn & diễn viên
                      const Text(
                        'Đạo diễn & Diễn viên',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: castAndCrew.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: _buildPersonWidget(castAndCrew[index]),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Phần tóm tắt
                      const Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        detail['overview'] ?? 'Không có tóm tắt.',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 24),

                      // Season selector và danh sách tập phim
                      const Text(
                        'Danh sách tập',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (provider.availableSeasons.isNotEmpty)
                        SizedBox(
                          height: 50,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: provider.availableSeasons.map((sn) {
                              final selected = sn == provider.currentSeason;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                child: GestureDetector(
                                  onTap: () => provider.loadSeasonEpisodes(widget.seriesId, sn),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected ? Colors.blueAccent : Colors.grey[800],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Season $sn',
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 8),

                      if (provider.isLoadingEpisodes)
                        const Center(child: CircularProgressIndicator()),
                      if (provider.episodesError != null)
                        Center(child: Text('Error: ${provider.episodesError}')),
                      
                      // Bọc ListView.separated trong Expanded
                      // để nó chỉ chiếm phần còn lại của không gian
                      if (provider.currentEpisodes.isNotEmpty)
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.currentEpisodes.length,
                          separatorBuilder: (_, __) => const Divider(color: Colors.white24),
                          itemBuilder: (context, i) {
                            final ep = provider.currentEpisodes[i];
                            return ListTile(
                              isThreeLine: true,
                              leading: ep.stillPath.isNotEmpty
                                  ? Image.network(
                                      'https://image.tmdb.org/t/p/w154${ep.stillPath}',
                                      width: 100,
                                      fit: BoxFit.cover,
                                    )
                                  : const SizedBox(
                                      width: 100,
                                      child: Icon(Icons.movie, color: Colors.white54, size: 50),
                                    ),
                              title: Text(
                                'E${ep.episodeNumber}: ${ep.name}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                ep.overview,
                                style: const TextStyle(color: Colors.white70),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () {
                                final episodes = provider.currentEpisodes.map((e) {
                                  final id = '${widget.seriesId}_${e.seasonNumber}_${e.episodeNumber}';
                                  final videoUrl = 'assets/videos/${widget.seriesId}/s${e.seasonNumber}e${e.episodeNumber}.mp4';
                                  final subtitles = {
                                    'en': 'assets/subtitles/${widget.seriesId}/s${e.seasonNumber}e${e.episodeNumber}_en.srt',
                                    'vi': 'assets/subtitles/${widget.seriesId}/s${e.seasonNumber}e${e.episodeNumber}_vi.srt',
                                  };
                                  return EpisodeItem(
                                    videoUrl: videoUrl,
                                    title: 'S${e.seasonNumber}E${e.episodeNumber}: ${e.name}',
                                    subtitles: subtitles,
                                    id: id,
                                  );
                                }).toList();

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PlayerScreenWithSubtitles(
                                      playlist: episodes,
                                      startIndex: i,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      const SizedBox(height: 20),
                    ],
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