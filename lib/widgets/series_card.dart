import 'package:flutter/material.dart';
import '../data/models/series.dart';

class SeriesCard extends StatelessWidget {
  final SeriesSummary series;
  final VoidCallback onTap;

  const SeriesCard({super.key, required this.series, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final poster = series.posterPath.isNotEmpty
        ? 'https://image.tmdb.org/t/p/w342${series.posterPath}'
        : null;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            poster != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      poster,
                      height: 200,
                      width: 140,
                      fit: BoxFit.cover,
                    ),
                  )
                : Container(
                    height: 200,
                    width: 140,
                    color: Colors.grey,
                    child: const Icon(Icons.tv, size: 40),
                  ),
            const SizedBox(height: 8),
            Text(
              series.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('⭐ ${series.voteAverage.toStringAsFixed(1)}'),
          ],
        ),
      ),
    );
  }
}
