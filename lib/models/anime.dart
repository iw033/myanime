/// One anime. fromJson is null-safe for EVERY field:
/// real APIs send null (e.g. upcoming anime have no rating or cover).
class Anime {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String? rating; // averageRating is a String in Kitsu ("82.35")
  final int? episodeCount; // a number

  const Anime({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.rating,
    this.episodeCount,
  });

  String get ratingText => rating ?? 'N/A';

  String get episodesText =>
      episodeCount == null ? 'Episodes: N/A' : '$episodeCount episodes';

  factory Anime.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    if (id.isEmpty) throw const FormatException('Anime without id');

    final rawAttrs = json['attributes'];
    final Map attrs = rawAttrs is Map ? rawAttrs : const {};

    final title = attrs['canonicalTitle'];
    final description = attrs['description'];
    final rating = attrs['averageRating'];
    final episodes = attrs['episodeCount'];

    String? imageUrl;
    final poster = attrs['posterImage'];
    if (poster is Map) {
      for (final key in ['medium', 'small', 'original']) {
        final value = poster[key];
        if (value is String && value.isNotEmpty) {
          imageUrl = value;
          break;
        }
      }
    }

    String? ratingText;
    if (rating is String && rating.trim().isNotEmpty) {
      ratingText = rating.trim();
    } else if (rating is num) {
      ratingText = rating.toString();
    }

    return Anime(
      id: id,
      title: title is String && title.trim().isNotEmpty
          ? title.trim()
          : 'Untitled',
      description: description is String && description.trim().isNotEmpty
          ? description.trim()
          : 'No description',
      imageUrl: imageUrl,
      rating: ratingText,
      episodeCount: episodes is num ? episodes.toInt() : null,
    );
  }
}
