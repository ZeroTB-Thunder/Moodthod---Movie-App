import 'package:flutter/material.dart';
import '../services/movie_service.dart';
import '../data/models/movie.dart';

class MovieProvider with ChangeNotifier {
  final MovieService _service = MovieService();

  List<Movie> nowPlaying = [];
  bool isLoading = false;
  String? error;

  // danh sách phim lẻ theo thể loại
  List<Movie> actionMovies = [];
  List<Movie> adventureMovies = [];
  List<Movie> comedyMovies = [];
  List<Movie> horrorMovies = [];
  List<Movie> romanceMovies = [];

   Future<void> loadMoviesByGenre(int genreId) async {
    try {
      final results = await _service.getMoviesByGenre(genreId);
      switch (genreId) {
        case 28: // Hành Động
          actionMovies = results;
          break;
        case 12: // Phiêu Lưu
          adventureMovies = results;
          break;
        case 35: // Hài
          comedyMovies = results;
          break;
        case 27: // Kinh Dị
          horrorMovies = results;
          break;
        case 10749: // Tình Cảm
          romanceMovies = results;
          break;
      }
    } catch (e) {
      // Xử lý lỗi ở đây
    }
    notifyListeners();
  }

  Future<void> loadNowPlaying() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final results = await _service.fetchNowPlaying();
      nowPlaying = results.map((e) => Movie.fromJson(e)).toList();
    } catch (e) {
      error = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<List<Movie>> search(String query) async {
    final results = await _service.searchMovies(query);
    return results.map((e) => Movie.fromJson(e)).toList();
  }

  Future<String?> getTrailerYoutubeKey(int movieId) async {
  try {
    final results = await _service.fetchMovieVideos(movieId);
    final yt = results.firstWhere(
      (v) => v['site'] == 'YouTube' && (v['type'] == 'Trailer' || v['type'] == 'Teaser'),
      orElse: () => null,
    );
    if (yt != null) return yt['key'];
  } catch (_) {}
  return null;
}
}