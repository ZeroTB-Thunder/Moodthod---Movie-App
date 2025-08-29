import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/movie.dart';
import '../data/models/person.dart'; // Import mô hình Person
import '../providers/watchlist_provider.dart';
import '../services/movie_service.dart'; // Import MovieService

class DetailScreen extends StatefulWidget {
  final Movie movie;
  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<List<Person>> _creditsFuture;
  final MovieService _movieService = MovieService();
  final String _imagePathPrefix = 'https://image.tmdb.org/t/p/w200';

  @override
  void initState() {
    super.initState();
    _creditsFuture = _fetchCredits();
  }

  Future<List<Person>> _fetchCredits() async {
    final Map<String, dynamic> creditsData = await _movieService.fetchMovieCredits(widget.movie.id);

    final List<Person> people = [];

    // Lấy danh sách diễn viên (cast)
    final List<dynamic> castList = creditsData['cast'] ?? [];
    for (var castMember in castList) {
      people.add(Person.fromJson(castMember));
    }

    // Lấy danh sách đạo diễn (crew)
    final List<dynamic> crewList = creditsData['crew'] ?? [];
    for (var crewMember in crewList) {
      if (crewMember['job'] == 'Director') {
        people.add(Person.fromJson(crewMember));
      }
    }

    return people;
  }
  
  // Widget con để tạo các thẻ thông tin nhỏ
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
  Widget build(BuildContext context) {
    final watchlist = context.watch<WatchlistProvider>();
    final inList = watchlist.contains(widget.movie);
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.movie.title),
        actions: [
          IconButton(
            icon: Icon(inList ? Icons.bookmark : Icons.bookmark_border),
            color: Colors.white,
            onPressed: () {
              if (inList) {
                context.read<WatchlistProvider>().remove(widget.movie);
              } else {
                context.read<WatchlistProvider>().add(widget.movie);
              }
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.movie.posterPath.isNotEmpty)
              Image.network('https://image.tmdb.org/t/p/w500${widget.movie.posterPath}'),
            
            const SizedBox(height: 12),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.movie.title,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        'Rate ${widget.movie.voteAverage.toStringAsFixed(1)}',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      _buildInfoTag(widget.movie.releaseDate.isNotEmpty ? widget.movie.releaseDate.substring(0, 4) : ''),
                      const SizedBox(width: 8),
                      // TMDB không có T13, Phụ đề, Việt Nam, bạn có thể thêm logic riêng ở đây nếu muốn
                      _buildInfoTag('T13'),
                      const SizedBox(width: 8),
                      _buildInfoTag('Phụ đề'),
                      const SizedBox(width: 8),
                      _buildInfoTag('Việt Nam'),
                    ],
                  ),

                  const SizedBox(height: 24),
                  
                  const Text(
                    'Đạo diễn & Diễn viên',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),

                  FutureBuilder<List<Person>>(
                    future: _creditsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.red)));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text('Không có thông tin diễn viên', style: TextStyle(color: Colors.white)));
                      } else {
                        final credits = snapshot.data!;
                        return SizedBox(
                          height: 120, // Chiều cao cố định
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: credits.length,
                            itemBuilder: (context, index) {
                              final person = credits[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: _buildPersonWidget(person),
                              );
                            },
                          ),
                        );
                      }
                    },
                  ),
                  
                  const SizedBox(height: 24),

                  const Text(
                    'Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.movie.overview,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonWidget(Person person) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: person.profilePath != null
                ? NetworkImage('$_imagePathPrefix${person.profilePath}')
                : null,
            child: person.profilePath == null
                ? const Icon(Icons.person, size: 40, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 8),
          Text(
            person.name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            person.job ?? person.character ?? '', // Hiển thị vai trò hoặc vai diễn
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}