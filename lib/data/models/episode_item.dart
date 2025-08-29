// lib/data/models/episode_item.dart

class EpisodeItem {
  final String videoUrl;
  final String title;
  final Map<String, String> subtitles;
  final String id;

  EpisodeItem({
    required this.videoUrl,
    required this.title,
    required this.subtitles,
    required this.id,
  });
}