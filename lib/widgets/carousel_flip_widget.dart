import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';

import '../providers/movie_provider.dart';
import '../data/models/movie.dart';
import '../screens/detail_screen.dart';
import 'videocard.dart'; // chứa FlipVideoCard

class DynamicBackgroundCarousel extends StatefulWidget {
  const DynamicBackgroundCarousel({super.key});

  @override
  State<DynamicBackgroundCarousel> createState() => _DynamicBackgroundCarouselState();
}

class _DynamicBackgroundCarouselState extends State<DynamicBackgroundCarousel> {
  int _currentIndex = 0;
  final Map<int, String?> _trailerCache = {};

  @override
  Widget build(BuildContext context) {
    final movieProvider = context.watch<MovieProvider>();

    if (movieProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (movieProvider.error != null) {
      return Center(child: Text('Error: ${movieProvider.error}'));
    }
    if (movieProvider.nowPlaying.isEmpty) {
      return const Center(child: Text('No movies found'));
    }

    final movies = movieProvider.nowPlaying;

    return Stack(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: SizedBox.expand(
            key: ValueKey<int>(_currentIndex),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (movies[_currentIndex].posterPath.isNotEmpty)
                  Image.network(
                    'https://image.tmdb.org/t/p/w500${movies[_currentIndex].posterPath}',
                    fit: BoxFit.cover,
                  )
                else
                  Container(color: Colors.grey),
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(color: Colors.black.withOpacity(0.4)),
                ),
              ],
            ),
          ),
        ),
        // Đây là phần đã được chỉnh sửa để khắc phục lỗi.
        // SingleChildScrollView cho phép nội dung cuộn để không bị tràn.
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CarouselSlider.builder(
                itemCount: movies.length,
                itemBuilder: (context, index, realIndex) {
                  final movie = movies[index];
                  return FutureBuilder<String?>(
                    future: movieProvider.getTrailerYoutubeKey(movie.id),
                    builder: (context, snap) {
                      final ytKey = snap.data;
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black38,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: FlipVideoCard(
                            imagePath: movie.posterPath.isNotEmpty
                                ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
                                : '',
                            youTubeKey: ytKey,
                          ),
                        ),
                      );
                    },
                  );
                },
                options: CarouselOptions(
                  height: 500,
                  enlargeCenterPage: true,
                  viewportFraction: 0.6,
                  enableInfiniteScroll: true,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 3),
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                movies[_currentIndex].title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 80,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.purpleAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}