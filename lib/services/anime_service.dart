import 'dart:math';

import 'package:dio/dio.dart';
import 'package:myanime_1/core/api_client.dart';
import 'package:myanime_1/core/api_exception.dart';
import 'package:myanime_1/models/anime.dart';

/// One page of results.
class AnimePage {
  final List<Anime> items;
  final bool hasNext; // true only if the response has links.next
  final int total; // meta.count

  const AnimePage({
    required this.items,
    required this.hasNext,
    required this.total,
  });
}

class AnimeService {
  AnimeService._();

  /// 20 is the maximum page size Kitsu allows.
  static const pageSize = 20;

  /// Only the fields our screens show (sparse fieldsets).
  static const _fields =
      'canonicalTitle,description,averageRating,posterImage,episodeCount';

  /// The list for Home: pagination + optional search + optional status.
  static Future<AnimePage> getAnimes({
    int offset = 0,
    String search = '',
    String? status,
  }) {
    final text = search.trim();
    return _fetch({
      'page[limit]': pageSize,
      'page[offset]': offset,
      if (text.isNotEmpty) 'filter[text]': text,
      if (status != null) 'filter[status]': status,
    });
  }

  /// ALL favourites in ONE request: GET /anime?filter[id]=1,5,11
  /// (Kitsu allows max 20 per request, so more than 20 ids are split
  /// into groups of 20, never one request per anime.)
  static Future<List<Anime>> getByIds(List<String> ids) async {
    final result = <Anime>[];
    for (var i = 0; i < ids.length; i += pageSize) {
      final chunk = ids.sublist(i, min(i + pageSize, ids.length));
      final page = await _fetch({
        'filter[id]': chunk.join(','),
        'page[limit]': pageSize,
      });
      result.addAll(page.items);
    }
    return result;
  }

  static Future<AnimePage> _fetch(Map<String, dynamic> params) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {'fields[anime]': _fields, ...params},
      );

      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as List;

      // One broken anime must never break the whole page: skip it.
      final items = <Anime>[];
      for (final item in data) {
        try {
          items.add(Anime.fromJson(item as Map<String, dynamic>));
        } catch (_) {
          continue;
        }
      }

      final links = body['links'];
      final hasNext = links is Map && links['next'] != null;

      final meta = body['meta'];
      final count = meta is Map ? meta['count'] : null;
      final total = count is num ? count.toInt() : items.length;

      return AnimePage(items: items, hasNext: hasNext, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
