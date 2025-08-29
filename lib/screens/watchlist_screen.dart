import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/movie_card.dart';
import 'detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final list = context.watch<WatchlistProvider>().watchlist;
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: list.isEmpty
          ? const Center(child: Text('No movies added yet.'))
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final movie = list[i];
                return MovieCard(
                  movie: movie,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DetailScreen(movie: movie))),
                );
              },
            ),
    );
  }
}
