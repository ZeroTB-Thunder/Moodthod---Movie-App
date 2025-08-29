import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:demo1/data/models/genre.dart';
import 'package:demo1/data/models/movie.dart';

class MovieService {
  static final _baseUrl = 'https://api.themoviedb.org/3';
  final String _apiKey = dotenv.env['TMDB_API_KEY'] ?? '';

  Future<List<dynamic>> fetchNowPlaying() async {
    final url = Uri.parse('$_baseUrl/movie/now_playing?api_key=$_apiKey&language=vi-VN&page=1');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return body['results'];
    } else {
      throw Exception('Failed to load now playing movies');
    }
  }

  Future<List<dynamic>> searchMovies(String query) async {
     final url = Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&language=vi-VN&query=${Uri.encodeComponent(query)}&page=1&include_adult=false');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return body['results'];
    } else {
      throw Exception('Search failed');
    }
  }

  Future<Map<String, dynamic>> fetchMovieDetail(int movieId) async {
    final url = Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Detail fetch failed');
    }
  }

  Future<List<dynamic>> fetchMovieVideos(int movieId) async {
  final url = Uri.parse('https://api.themoviedb.org/3/movie/$movieId/videos?api_key=${dotenv.env['TMDB_API_KEY']}&language=en-US');
  final res = await http.get(url);
  if (res.statusCode == 200) {
    return jsonDecode(res.body)['results'];
  }
  throw Exception('Failed to fetch movie videos');
}

  Future<List<Genre>> getMovieGenres() async {
    final url = Uri.parse('$_baseUrl/genre/movie/list?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> genresJson = jsonDecode(res.body)['genres'];
      return genresJson.map((json) => Genre.fromJson(json)).toList();
    }
    throw Exception('Failed to get movie genres');
  }

   Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1}) async {
    final url = Uri.parse('$_baseUrl/discover/movie?api_key=$_apiKey&language=vi-VN&with_genres=$genreId&page=$page');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> moviesJson = jsonDecode(res.body)['results'];
      return moviesJson.map((json) => Movie.fromJson(json)).toList();
    }
    throw Exception('Failed to get movies by genre');
  }

 Future<Map<String, dynamic>> fetchMovieCredits(int movieId) async {
    final url = Uri.parse('$_baseUrl/movie/$movieId/credits?api_key=$_apiKey');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load movie credits');
    }
  }

}
