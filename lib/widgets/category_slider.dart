import 'package:flutter/material.dart';
import 'package:demo1/widgets/movie_card.dart';
import 'package:demo1/widgets/series_card.dart';
import 'package:demo1/data/models/movie.dart';
import 'package:demo1/data/models/series.dart';
import 'package:demo1/screens/detail_screen.dart'; 
import 'package:demo1/screens/series_detail_screen.dart'; 

class CategorySlider extends StatelessWidget {
  final String title;
  final List<dynamic> items;
  final bool isMovie;

  const CategorySlider({
    super.key,
    required this.title,
    required this.items,
    required this.isMovie,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 280, // Chiều cao cố định cho slider
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              if (isMovie) {
                return MovieCard(
                  movie: item as Movie,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(movie: item),
                      ),
                    );
                  },
                );
              } else {
                return SeriesCard(
                  series: item as SeriesSummary,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SeriesDetailScreen(seriesId: item.id, seriesName: item.name),
                      ),
                    );
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }
}