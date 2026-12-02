import 'dart:async';

import 'package:flutter/material.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';
import 'package:myanime_1/services/auth_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<Anime> _animes = [];
  Set<String> _favIds = {}; // Home's OWN copy of the favourites (see Part C)

  int _offset = 0;
  bool _isLoading = false; // blocks double requests
  bool _hasNext = true; // false when the response has no links.next
  int? _total; // meta.count of the current list
  String? _firstError; // error while loading the first page

  String _query = '';
  String? _status; // null = all, 'upcoming' = upcoming only

  // Every reload gets a new number. A late answer of an OLD search is ignored.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _loadFavourites();
    _fetch();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _fetch(); // _fetch ignores the call if a request is already running
    }
  }

  Future<void> _loadFavourites() async {
    final ids = await FavouritesService.getIds();
    if (!mounted) return;
    setState(() => _favIds = ids.toSet());
  }

  /// Loads the NEXT page (or the first one after a reload).
  Future<void> _fetch() async {
    if (_isLoading || !_hasNext) return;

    final generation = _generation;
    setState(() => _isLoading = true);

    try {
      final page = await AnimeService.getAnimes(
        offset: _offset,
        search: _query,
        status: _status,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _animes.addAll(page.items);
        _offset += AnimeService.pageSize;
        _hasNext = page.hasNext;
        _total = page.total;
        _firstError = null;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _isLoading = false;
        if (_animes.isEmpty) _firstError = e.message;
      });
      if (_animes.isNotEmpty) {
        // Page 2 or later failed: SnackBar. Scrolling again retries.
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  /// Start again from the first page (refresh, new search, new filter).
  Future<void> _reload() {
    _generation++;
    setState(() {
      _animes.clear();
      _offset = 0;
      _hasNext = true;
      _isLoading = false;
      _total = null;
      _firstError = null;
    });
    return _fetch();
  }

  void _onSearchChanged(String value) {
    setState(() {}); // to show / hide the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final text = value.trim();
      if (text == _query) return;
      _query = text;
      _reload();
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    if (_query.isNotEmpty) {
      _query = '';
      _reload(); // the full list comes back
    } else {
      setState(() {});
    }
  }

  void _setStatus(String? status) {
    if (_status == status) return;
    _status = status;
    _reload();
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final ids = await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    setState(() => _favIds = ids.toSet());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.instance.logout(),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/home'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _status == null,
                  onSelected: (_) => _setStatus(null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Upcoming'),
                  selected: _status == 'upcoming',
                  onSelected: (_) => _setStatus('upcoming'),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  /// Messages must live in a scrollable, so pull to refresh also works there.
  Widget _centered(Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 300,
          child: Center(child: child),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_animes.isEmpty) {
      if (_firstError != null) {
        return _centered(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(_firstError!, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _reload, child: const Text('Retry')),
            ],
          ),
        );
      }
      if (_total == 0) {
        return _centered(
          Text(
            _query.isEmpty ? 'No anime found' : 'No results for "$_query"',
            textAlign: TextAlign.center,
          ),
        );
      }
      return _centered(const CircularProgressIndicator());
    }

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(8),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.58,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final anime = _animes[index];
              return AnimeCard(
                anime: anime,
                isFavourite: _favIds.contains(anime.id),
                onToggleFavourite: () => _toggleFavourite(anime),
              );
            }, childCount: _animes.length),
          ),
        ),
        if (_isLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
