import 'package:flutter/material.dart';
import '../services/media_service.dart';
import '../data/models/series.dart';

class SeriesProvider with ChangeNotifier {
  final MediaService _service = MediaService();

  // Popular series
  List<SeriesSummary> popularSeries = [];
  bool isLoadingPopular = false;
  String? popularError;

  // danh sách phim bộ theo thể loại
  List<SeriesSummary> actionAdventureSeries = [];
  List<SeriesSummary> comedySeries = [];
  List<SeriesSummary> scifiFantasySeries = [];
  List<SeriesSummary> dramaSeries = [];
  List<SeriesSummary> animationSeries = [];

  Future<void> loadSeriesByGenre(int genreId) async {
    try {
      final results = await _service.getTvShowsByGenre(genreId);
      switch (genreId) {
        case 10759: // Hành Động & Phiêu Lưu
          actionAdventureSeries = results;
          break;
        case 35: // Hài
          comedySeries = results;
          break;
        case 10765: // Khoa Học Viễn Tưởng & Giả Tưởng
          scifiFantasySeries = results;
          break;
        case 18: // Tâm Lý
          dramaSeries = results;
          break;
        case 16: // Hoạt Hình
          animationSeries = results;
          break;
      }
    } catch (e) {
      // Xử lý lỗi ở đây
    }
    notifyListeners();
  }

  // Seasons / episodes for selected series
  List<EpisodeSummary> currentEpisodes = [];
  bool isLoadingEpisodes = false;
  String? episodesError;
  int currentSeason = 1;
  List<int> availableSeasons = [];

  // Load popular TV series
  Future<void> loadPopularSeries() async {
    isLoadingPopular = true;
    popularError = null;
    notifyListeners();
    try {
      // Đã sửa: Chỉ gọi API một lần
      popularSeries = await _service.fetchPopularSeries();
    } catch (e) {
      popularError = e.toString();
    }
    isLoadingPopular = false;
    notifyListeners();
  }

  // Load seasons list then first season's episodes
  Future<void> loadSeriesSeasons(int seriesId) async {
    isLoadingEpisodes = true;
    episodesError = null;
    currentEpisodes = [];
    availableSeasons = [];
    notifyListeners();
    try {
      final detail = await _service.fetchSeriesDetail(seriesId);
      final seasons = detail['seasons'] as List<dynamic>;
      availableSeasons = seasons.map<int>((s) => s['season_number'] as int).toList();
      if (availableSeasons.isNotEmpty) {
        currentSeason = availableSeasons.first;
        await loadSeasonEpisodes(seriesId, currentSeason);
      }
    } catch (e) {
      episodesError = e.toString();
      isLoadingEpisodes = false;
      notifyListeners();
    }
  }

  // Load episodes of a given season
  Future<void> loadSeasonEpisodes(int seriesId, int seasonNumber) async {
    isLoadingEpisodes = true;
    episodesError = null;
    currentEpisodes = [];
    notifyListeners();
    try {
      final seasonDetail = await _service.fetchSeasonDetail(seriesId, seasonNumber);
      final eps = seasonDetail['episodes'] as List<dynamic>;
      currentEpisodes = eps
          .map<EpisodeSummary>((e) => EpisodeSummary.fromJson(e, seasonNumber))
          .toList();
      currentSeason = seasonNumber;
    } catch (e) {
      episodesError = e.toString();
    }
    isLoadingEpisodes = false;
    notifyListeners();
  }
}