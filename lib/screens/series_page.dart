import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../widgets/movie_card.dart';
import 'detail_screen.dart';

class SeriesPage extends StatefulWidget {
  const SeriesPage({super.key});

  @override
  State<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends State<SeriesPage> {
  @override
  void initState() {
    super.initState();
    // Load TV series data when page loads (you can create a `fetchTVShows` function similarly to `fetchNowPlaying`)
    context.read<MovieProvider>().loadNowPlaying();  // Use series function instead if created
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Popular TV Series'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Text('Error: ${provider.error}'))
              : ListView.builder(
                  itemCount: provider.nowPlaying.length, // You will need to map it to TV shows later
                  itemBuilder: (context, i) {
                    final series = provider.nowPlaying[i];  // Replace with series data
                    return MovieCard(  // Use the same widget for series
                      movie: series,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(movie: series),  // Replace with a SeriesDetailScreen later
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
