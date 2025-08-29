import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/series_provider.dart';
import '../data/models/series.dart';
import 'series_detail_screen.dart';

class SeriesListScreen extends StatefulWidget {
  const SeriesListScreen({super.key});

  @override
  State<SeriesListScreen> createState() => _SeriesListScreenState();
}

class _SeriesListScreenState extends State<SeriesListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SeriesProvider>().loadPopularSeries();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SeriesProvider>();
    if (provider.isLoadingPopular) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (provider.popularError != null) {
      return Scaffold(body: Center(child: Text('Error: ${provider.popularError}')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('TV Series')),
      body: ListView.builder(
        itemCount: provider.popularSeries.length,
        itemBuilder: (context, i) {
          final s = provider.popularSeries[i];
          return ListTile(
            leading: s.posterPath.isNotEmpty
                ? Image.network('https://image.tmdb.org/t/p/w154${s.posterPath}', width: 60, fit: BoxFit.cover)
                : const SizedBox(width: 60),
            title: Text(s.name),
            subtitle: Text(s.overview, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SeriesDetailScreen(seriesId: s.id, seriesName: s.name),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
