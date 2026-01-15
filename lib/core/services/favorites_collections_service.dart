import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:quotevault/core/models/collection.dart';
import 'package:quotevault/core/models/quote.dart';

class FavoriteService {
  FavoriteService(this._client);

  final SupabaseClient _client;

  static const _favoritesTable = 'favorites';
  static const _quotesTable = 'quotes';
  Future<void> setFavorite({
    required String userId,
    required String quoteId,
    required bool isFavorite,
  }) async {
    debugPrint('[FavoriteService.setFavorite] '
        'userId=$userId, quoteId=$quoteId, isFavorite=$isFavorite');

    // Our `quotes.id` column is an integer (bigint) in Supabase, while
    // the `Quote.id` model is a String. Convert the String ID back to an int
    // when writing to the `favorites` table.
    final quotePk = int.tryParse(quoteId);

    try {
      if (isFavorite) {
        await _client.from(_favoritesTable).upsert({
              'user_id': userId,
              'quote_id': quotePk ?? quoteId,
            });
      } else {
        await _client
            .from(_favoritesTable)
            .delete()
            .eq('user_id', userId)
            .eq('quote_id', quotePk ?? quoteId);
      }
      debugPrint('[FavoriteService.setFavorite] success');
    } catch (e, st) {
      debugPrint('[FavoriteService.setFavorite] error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  Stream<List<Quote>> watchFavorites(String userId) {
    debugPrint('[FavoriteService.watchFavorites] userId=$userId');
    // For now, implement as polling via `stream` on the favorites table and
    // then joining quotes client-side.
    final favoritesStream = _client
        .from(_favoritesTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId);

    return favoritesStream.asyncMap((rows) async {
      debugPrint('[FavoriteService.watchFavorites] snapshot rows=${rows.length}');
      if (rows.isEmpty) return <Quote>[];

      // `quote_id` is stored as an integer foreign key; don't cast to String.
      final quoteIds = rows.map((r) => r['quote_id']).toList();

      final quotesData = await _client
          .from(_quotesTable)
          .select()
          .inFilter('id', quoteIds);

      final quoteRows = (quotesData as List<dynamic>).cast<Map<String, dynamic>>();
      debugPrint('[FavoriteService.watchFavorites] loaded quotes='
          '${quoteRows.length}');

      return quoteRows
          .map((row) => Quote(
                id: row['id'].toString(),
                text: row['text'] as String,
                author: row['author'] as String,
                category: row['category'] as String?,
                createdAt: row['created_at'] != null
                    ? DateTime.tryParse(row['created_at'].toString())
                    : null,
                isFavorite: true,
              ))
          .toList();
    });
  }
}

class CollectionsService {
  CollectionsService(this._client);

  final SupabaseClient _client;

  static const _collectionsTable = 'collections';
  static const _collectionQuotesTable = 'collection_quotes';
  static const _quotesTable = 'quotes';

  Stream<List<Collection>> watchCollections(String userId) {
    debugPrint('[CollectionsService.watchCollections] userId=$userId');
    final stream = _client
        .from(_collectionsTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId);

    return stream.map((rows) {
      debugPrint('[CollectionsService.watchCollections] snapshot rows=${rows.length}');
      return rows
          .map((row) => Collection(
                id: row['id'].toString(),
                userId: row['user_id'].toString(),
                name: row['name'] as String,
                createdAt: row['created_at'] != null
                    ? DateTime.tryParse(row['created_at'].toString())
                    : null,
                // quoteCount will be populated separately when needed.
                quoteCount: 0,
              ))
          .toList();
    });
  }
  Future<Collection> createCollection({
    required String userId,
    required String name,
  }) async {
    debugPrint('[CollectionsService.createCollection] '
        'userId=$userId, name="$name"');

    final data = await _client
        .from(_collectionsTable)
        .insert({
          'user_id': userId,
          'name': name,
        })
        .select()
        .single();

    final collection = Collection(
      id: data['id'].toString(),
      userId: data['user_id'].toString(),
      name: data['name'] as String,
      createdAt: data['created_at'] != null
          ? DateTime.tryParse(data['created_at'].toString())
          : null,
    );

    debugPrint('[CollectionsService.createCollection] success: '
        'id=${collection.id}, name=${collection.name}');
    return collection;
  }

  Future<void> renameCollection({
    required String collectionId,
    required String newName,
  }) async {
    debugPrint('[CollectionsService.renameCollection] '
        'id=$collectionId, newName="$newName"');
    await _client
        .from(_collectionsTable)
        .update({'name': newName})
        .eq('id', collectionId);
  }

  Future<void> deleteCollection(String collectionId) async {
    debugPrint('[CollectionsService.deleteCollection] id=$collectionId');
    await _client
        .from(_collectionsTable)
        .delete()
        .eq('id', collectionId);
  }

  Stream<List<Quote>> watchCollectionQuotes(String collectionId) {
    debugPrint('[CollectionsService.watchCollectionQuotes] '
        'collectionId=$collectionId');
    final stream = _client
        .from(_collectionQuotesTable)
        .stream(primaryKey: ['id'])
        .eq('collection_id', collectionId);

    return stream.asyncMap((rows) async {
      debugPrint('[CollectionsService.watchCollectionQuotes] '
          'snapshot rows=${rows.length}');
      if (rows.isEmpty) return <Quote>[];

      // `quote_id` is stored as an integer foreign key; keep its native type.
      final quoteIds = rows.map((r) => r['quote_id']).toList();

      final quotesData = await _client
          .from(_quotesTable)
          .select()
          .inFilter('id', quoteIds);

      final quoteRows = (quotesData as List<dynamic>).cast<Map<String, dynamic>>();
      debugPrint('[CollectionsService.watchCollectionQuotes] '
          'loaded quotes=${quoteRows.length}');

      return quoteRows
          .map((row) => Quote(
                id: row['id'].toString(),
                text: row['text'] as String,
                author: row['author'] as String,
                category: row['category'] as String?,
                createdAt: row['created_at'] != null
                    ? DateTime.tryParse(row['created_at'].toString())
                    : null,
                // `isFavorite` may be enriched elsewhere.
                isFavorite: false,
              ))
          .toList();
    });
  }

  Future<void> addQuoteToCollection({
    required String collectionId,
    required String quoteId,
  }) async {
    debugPrint('[CollectionsService.addQuoteToCollection] '
        'collectionId=$collectionId, quoteId=$quoteId');

    final quotePk = int.tryParse(quoteId);

    await _client.from(_collectionQuotesTable).upsert({
          'collection_id': collectionId,
          'quote_id': quotePk ?? quoteId,
        });
  }

  Future<void> removeQuoteFromCollection({
    required String collectionId,
    required String quoteId,
  }) async {
    debugPrint('[CollectionsService.removeQuoteFromCollection] '
        'collectionId=$collectionId, quoteId=$quoteId');

    final quotePk = int.tryParse(quoteId);

    await _client
        .from(_collectionQuotesTable)
        .delete()
        .eq('collection_id', collectionId)
        .eq('quote_id', quotePk ?? quoteId);
  }
}
