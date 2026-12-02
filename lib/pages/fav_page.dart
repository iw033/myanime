import 'package:flutter/material.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';
import 'package:myanime_1/services/auth_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> _animes = []; // Favourites' OWN copy of the favourites
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    debugPrint('Fav: initState');
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final ids = await FavouritesService.getIds();
      // ONE request for all the favourites: /anime?filter[id]=1,5,11
      final animes = ids.isEmpty ? <Anime>[] : await AnimeService.getByIds(ids);

      // Keep the order in which the user added them.
      final order = {for (var i = 0; i < ids.length; i++) ids[i]: i};
      animes.sort((a, b) => (order[a.id] ?? 0).compareTo(order[b.id] ?? 0));

      if (!mounted) return;
      setState(() {
        _animes = animes;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _remove(Anime anime) async {
    await FavouritesService.remove(anime.id);
    if (!mounted) return;
    // Removed from the list right away.
    setState(() => _animes.removeWhere((a) => a.id == anime.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.instance.logout(),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/fav'),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(_error!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_animes.isEmpty) {
      return const Center(child: Text('No favourites yet'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.58,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _animes.length,
      itemBuilder: (context, index) {
        final anime = _animes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onToggleFavourite: () => _remove(anime),
        );
      },
    );
  }
}
