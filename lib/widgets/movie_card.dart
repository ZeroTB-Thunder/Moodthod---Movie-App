import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../data/models/movie.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieCard({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final poster = movie.posterPath.isNotEmpty
        ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
        : null;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            poster != null
                ? CachedNetworkImage(
                    imageUrl: poster,
                    height: 200,
                    fit: BoxFit.cover,
                    placeholder: (c, _) => const SizedBox(
                        height: 200, child: Center(child: CircularProgressIndicator())),
                    errorWidget: (c, _, __) => Container(
                      height: 200,
                      color: Colors.grey,
                      child: const Icon(Icons.broken_image),
                    ),
                  )
                : Container(
                    height: 200,
                    color: Colors.grey,
                    child: const Icon(Icons.movie),
                  ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('⭐ ${movie.voteAverage.toStringAsFixed(1)}'),
          ],
        ),
      ),
    );
  }
}
