import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:demo1/data/models/genre.dart';
import 'package:demo1/data/models/series.dart';


class MediaService {
  static final _baseUrl = 'https://api.themoviedb.org/3';
  final String _apiKey = dotenv.env['TMDB_API_KEY'] ?? '';

  // Thêm hàm này để lấy URL video từ Vimeo
  Future<String?> fetchVimeoVideoUrl(String vimeoVideoId) async {
    // Thay thế bằng Vimeo Access Token của bạn
    final vimeoApiKey = dotenv.env['VIMEO_ACCESS_TOKEN'] ?? '';
    final url = Uri.parse('https://api.vimeo.com/videos/$vimeoVideoId');
    
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $vimeoApiKey',
          'Accept': 'application/vnd.vimeo.*+json;version=3.4',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final files = data['files'] as List<dynamic>;
        
        // Tìm file HLS (stream) có độ phân giải cao nhất
        final hlsFile = files.firstWhere(
          (file) => file['quality'] == '1080p' && file['width'] >= 1920, // Tùy chọn chất lượng
          orElse: () => null,
        );

        if (hlsFile != null) {
          return hlsFile['link'] as String?;
        }
      }
    } catch (e) {
      print('Lỗi khi lấy URL Vimeo: $e');
    }
    return null;
  }

  // Lấy TV Series phổ biến
    Future<List<SeriesSummary>> fetchPopularSeries({int page = 1}) async {
    final url = Uri.parse('$_baseUrl/tv/popular?api_key=$_apiKey&language=vi-VN&page=$page');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> seriesJson = jsonDecode(res.body)['results'];
      return seriesJson.map((json) => SeriesSummary.fromJson(json)).toList();
    }
    throw Exception('Failed to load popular series');
  }

  // Tìm kiếm TV Series
  Future<List<dynamic>> searchSeries(String query) async {
    final url = Uri.parse(
        '$_baseUrl/search/tv?api_key=$_apiKey&language=vi-VN&query=${Uri.encodeComponent(query)}&page=1');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body)['results'];
    }
    throw Exception('Series search failed');
  }

  // Chi tiết series (để lấy season list)
  Future<Map<String, dynamic>> fetchSeriesDetail(int tvId) async {
    final url = Uri.parse('$_baseUrl/tv/$tvId?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Failed to fetch series detail');
  }

   Future<Map<String, dynamic>> fetchSeriesCredits(int seriesId) async {
    final url = Uri.parse('$_baseUrl/tv/$seriesId/credits?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load series credits');
    }
  }

   Future<List<Genre>> getTvShowGenres() async {
    final url = Uri.parse('$_baseUrl/genre/tv/list?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> genresJson = jsonDecode(res.body)['genres'];
      return genresJson.map((json) => Genre.fromJson(json)).toList();
    }
    throw Exception('Failed to get TV show genres');
  }

   Future<List<SeriesSummary>> getTvShowsByGenre(int genreId, {int page = 1}) async {
    final url = Uri.parse('$_baseUrl/discover/tv?api_key=$_apiKey&language=vi-VN&with_genres=$genreId&page=$page');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> tvShowsJson = jsonDecode(res.body)['results'];
      return tvShowsJson.map((json) => SeriesSummary.fromJson(json)).toList();
    }
    throw Exception('Failed to get TV shows by genre');
  }


  Future<Map<String, dynamic>> fetchSeasonDetail(int tvId, int seasonNumber) async {
    final url = Uri.parse('$_baseUrl/tv/$tvId/season/$seasonNumber?api_key=$_apiKey&language=vi-VN');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Failed to fetch season detail');
  }
}


