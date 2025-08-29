import 'dart:convert';
import 'package:http/http.dart' as http;

class VimeoService {
  final String _accessToken = 'c24e04cc071609b81721fd288b93863e'; 
  final String _baseUrl = 'https://api.vimeo.com';

  Future<Map<String, dynamic>> getVideoUrl(String videoId) async {
    final url = Uri.parse('$_baseUrl/videos/$videoId');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_accessToken',
        'Accept': 'application/vnd.vimeo.*+json;version=3.4',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> files = data['files'];
      final video = files.firstWhere((file) => file['quality'] == 'hd', orElse: () => files.first);

      return {
        'videoUrl': video['link_secure'],

        'subtitles': {}
      };
    } else {
      throw Exception('Failed to load video: ${response.body}');
    }
  }
}