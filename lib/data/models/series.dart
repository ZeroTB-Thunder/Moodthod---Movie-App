class SeriesSummary {
  final int id;
  final String name;
  final String posterPath;
  final double voteAverage;
  final String releaseDate;
  final String overview;

  SeriesSummary({
    required this.id,
    required this.name,
    required this.posterPath,
    required this.overview,
    required this.voteAverage,
    required this.releaseDate,
  });

  factory SeriesSummary.fromJson(Map<String, dynamic> json) {
    return SeriesSummary(
      id: json['id'],
      name: json['name'] ?? '',
      posterPath: json['poster_path'] ?? '',
      overview: json['overview'] ?? '',
       voteAverage: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
    );
  }
}

class EpisodeSummary {
  final int episodeNumber;
  final String name;
  final String overview;
  final String stillPath;
  final int seasonNumber;

  EpisodeSummary({
    required this.episodeNumber,
    required this.name,
    required this.overview,
    required this.stillPath,
    required this.seasonNumber,
  });

  factory EpisodeSummary.fromJson(Map<String, dynamic> json, int seasonNumber) {
    return EpisodeSummary(
      episodeNumber: json['episode_number'],
      name: json['name'] ?? '',
      overview: json['overview'] ?? '',
      stillPath: json['still_path'] ?? '',
      seasonNumber: seasonNumber,
    );
  }
}
