import 'package:flutter/material.dart';
import '../data/models/movie.dart';

class WatchlistProvider with ChangeNotifier {
  final List<Movie> _watchlist = [];

  List<Movie> get watchlist => List.unmodifiable(_watchlist);

  void add(Movie m) {
    if (!_watchlist.any((e) => e.id == m.id)) {
      _watchlist.add(m);
      notifyListeners();
    }
  }

  void remove(Movie m) {
    _watchlist.removeWhere((e) => e.id == m.id);
    notifyListeners();
  }

  bool contains(Movie m) {
    return _watchlist.any((e) => e.id == m.id);
  }
}
