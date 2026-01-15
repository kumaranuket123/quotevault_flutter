import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:quotevault/core/models/quote.dart';
import 'package:quotevault/core/services/quote_service.dart';

/// Supabase-backed implementation of [QuoteService].
class SupabaseQuoteService implements QuoteService {
  SupabaseQuoteService(this._client);

  final SupabaseClient _client;

  static const _quotesTable = 'quotes';

  @override
  Future<QuotePage> fetchQuotes(QuoteQuery query) async {
    debugPrint('[SupabaseQuoteService.fetchQuotes] '
        'category=${query.category}, searchTerm="${query.searchTerm}", '
        'cursor=${query.cursor}, limit=${query.limit}');

    final limit = query.limit;

    // Use a simple integer offset cursor stored as a string.
    final offset = int.tryParse(query.cursor ?? '0') ?? 0;

    try {
      // Simpler, robust approach: load a recent slice from Supabase and apply
      // filtering/search/pagination on the client. For a quotes app this is
      // perfectly acceptable and avoids API surface differences.
      final raw = await _client
          .from(_quotesTable)
          .select()
          .order('created_at', ascending: false) as List<dynamic>;

      if (raw.isEmpty) {
        debugPrint('[SupabaseQuoteService.fetchQuotes] success: 0 items');
        return const QuotePage(items: [], hasMore: false, nextCursor: null);
      }

      var quotes = raw
          .cast<Map<String, dynamic>>()
          .map(_mapRowToQuote)
          // Ensure createdAt is non-null for pagination.
          .where((q) => q.createdAt != null)
          .toList();

      // Category filter (exact match on category string).
      if (query.category != null && query.category!.isNotEmpty) {
        quotes = quotes
            .where((q) => q.category == query.category)
            .toList();
      }

      // Text/author search (case-insensitive contains).
      if (query.searchTerm != null && query.searchTerm!.isNotEmpty) {
        final term = query.searchTerm!.toLowerCase();
        quotes = quotes
            .where((q) =>
                q.text.toLowerCase().contains(term) ||
                q.author.toLowerCase().contains(term))
            .toList();
      }

      // Offset-based pagination on the filtered list.
      final total = quotes.length;
      final pageItems = quotes.skip(offset).take(limit).toList();
      final hasMore = offset + limit < total;

      final nextCursor = hasMore ? (offset + limit).toString() : null;

      debugPrint('[SupabaseQuoteService.fetchQuotes] success: '
          'items=${pageItems.length}, hasMore=$hasMore, nextCursor=$nextCursor');

      return QuotePage(
        items: pageItems,
        hasMore: hasMore,
        nextCursor: nextCursor,
      );
    } catch (e, st) {
      debugPrint('[SupabaseQuoteService.fetchQuotes] error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  Quote _mapRowToQuote(Map<String, dynamic> row) {
    return Quote(
      id: row['id'].toString(),
      text: row['text'] as String,
      author: row['author'] as String,
      category: row['category'] as String?,
      createdAt: row['created_at'] != null
          ? DateTime.tryParse(row['created_at'].toString())
          : null,
      // `isFavorite` is derived elsewhere; default to false here.
      isFavorite: false,
    );
  }

  @override
  Future<Quote?> getQuoteById(String id) async {
    debugPrint('[SupabaseQuoteService.getQuoteById] id=$id');
    try {
      final data = await _client
          .from(_quotesTable)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (data == null) {
        debugPrint('[SupabaseQuoteService.getQuoteById] not found');
        return null;
      }
      final row = Map<String, dynamic>.from(data as Map);
      final quote = _mapRowToQuote(row);
      debugPrint('[SupabaseQuoteService.getQuoteById] success: ${quote.id}');
      return quote;
    } catch (e, st) {
      debugPrint('[SupabaseQuoteService.getQuoteById] error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  @override
  Future<Quote?> getQuoteOfTheDay() async {
    debugPrint('[SupabaseQuoteService.getQuoteOfTheDay] fetching latest quote');
    try {
      // Simple placeholder implementation: pick the latest quote.
      final data = await _client
          .from(_quotesTable)
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (data == null) {
        debugPrint('[SupabaseQuoteService.getQuoteOfTheDay] no quotes found');
        return null;
      }
      final row = Map<String, dynamic>.from(data as Map);
      final quote = _mapRowToQuote(row);
      debugPrint('[SupabaseQuoteService.getQuoteOfTheDay] success: ${quote.id}');
      return quote;
    } catch (e, st) {
      debugPrint('[SupabaseQuoteService.getQuoteOfTheDay] error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }
}
