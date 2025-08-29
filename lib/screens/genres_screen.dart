import 'package:flutter/material.dart';
import 'package:demo1/data/models/genre.dart';
import 'package:demo1/data/models/movie.dart';
import 'package:demo1/data/models/series.dart';
import 'package:demo1/services/movie_service.dart';
import 'package:demo1/services/media_service.dart';

class GenresScreen extends StatefulWidget {
  // Thêm tham số initialTabIndex vào constructor
  final int initialTabIndex;

  const GenresScreen({super.key, this.initialTabIndex = 0});

  @override
  State<GenresScreen> createState() => _GenresScreenState();
}

class _GenresScreenState extends State<GenresScreen> with TickerProviderStateMixin {
  final MovieService _movieService = MovieService();
  final MediaService _mediaService = MediaService();
  late Future<List<Genre>> _movieGenresFuture;
  late Future<List<Genre>> _tvGenresFuture;

  late TabController _tabController;
  Genre? _selectedMovieGenre;
  Genre? _selectedTvGenre;

  @override
  void initState() {
    super.initState();
    // Sử dụng initialTabIndex để khởi tạo TabController
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex);
    _movieGenresFuture = _movieService.getMovieGenres();
    _tvGenresFuture = _mediaService.getTvShowGenres();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onSelectMovieGenre(Genre genre) {
    setState(() {
      _selectedMovieGenre = genre;
    });
  }

  void _onSelectTvGenre(Genre genre) {
    setState(() {
      _selectedTvGenre = genre;
    });
  }

  Widget _buildGenreList(Future<List<Genre>> future, bool isMovie) {
    return FutureBuilder<List<Genre>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Không thể tải thể loại phim', style: TextStyle(color: Colors.white)));
        }

        final genres = snapshot.data!;
        final selectedGenre = isMovie ? _selectedMovieGenre : _selectedTvGenre;

        if (selectedGenre == null && genres.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            isMovie ? _onSelectMovieGenre(genres.first) : _onSelectTvGenre(genres.first);
          });
        }
        
        return Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: genres.length,
            itemBuilder: (context, index) {
              final genre = genres[index];
              final isSelected = genre.id == selectedGenre?.id;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: GestureDetector(
                  onTap: () => isMovie ? _onSelectMovieGenre(genre) : _onSelectTvGenre(genre),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blueAccent : Colors.grey[800],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        genre.name,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildContentList(bool isMovie) {
    final selectedGenre = isMovie ? _selectedMovieGenre : _selectedTvGenre;

    if (selectedGenre == null) {
      return const Center(child: Text('Vui lòng chọn một thể loại', style: TextStyle(color: Colors.white70)));
    }

    return FutureBuilder(
      future: isMovie
          ? _movieService.getMoviesByGenre(selectedGenre.id)
          : _mediaService.getTvShowsByGenre(selectedGenre.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Không thể tải dữ liệu', style: TextStyle(color: Colors.white)));
        }

        final items = snapshot.data as List<dynamic>;

        if (items.isEmpty) {
          return const Center(child: Text('Không có phim nào thuộc thể loại này.', style: TextStyle(color: Colors.white70)));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              color: Colors.grey[900],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: item.posterPath != null
                        ? Image.network(
                            'https://image.tmdb.org/t/p/w200${item.posterPath}',
                            fit: BoxFit.cover,
                          )
                        : const Center(child: Icon(Icons.movie, size: 50, color: Colors.white54)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      isMovie ? item.title : item.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Thể Loại Phim'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.white70,
          onTap: (index) {
            setState(() {});
          },
          tabs: const [
            Tab(text: 'Phim lẻ'),
            Tab(text: 'Phim bộ'),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Builder(
            builder: (context) {
              final isMovieTab = _tabController.index == 0;
              return _buildGenreList(isMovieTab ? _movieGenresFuture : _tvGenresFuture, isMovieTab);
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildContentList(true),
                _buildContentList(false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}