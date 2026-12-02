import 'package:flutter/material.dart';
import 'package:myanime_1/models/anime.dart';

/// A card for one anime. It owns no data: the page tells it if the anime
/// is a favourite and what to do when the heart is pressed.
class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavourite,
    required this.onToggleFavourite,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildImage(colors),
                Positioned(
                  top: 6,
                  left: 6,
                  child: IconButton(
                    tooltip: isFavourite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(4),
                      minimumSize: const Size(36, 36),
                    ),
                    onPressed: onToggleFavourite,
                    icon: Icon(
                      isFavourite ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      anime.rating == null ? 'N/A' : '★ ${anime.rating}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  anime.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(anime.episodesText, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  anime.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(ColorScheme colors) {
    final placeholder = Container(
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.image_not_supported_outlined,
          size: 40, color: colors.onSurfaceVariant),
    );

    final url = anime.imageUrl;
    if (url == null) return placeholder; // missing cover -> placeholder

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
