import 'package:quotevault/core/models/quote.dart';

/// Parameters for fetching a page of quotes from the backend.
class QuoteQuery {
  const QuoteQuery({
    this.category,
    this.searchTerm,
    this.limit = 20,
    this.cursor,
  });

  /// Optional category filter (e.g., Motivation, Love, Success, Wisdom, Humor).
  final String? category;

  /// Free-text search across quote text and author.
  final String? searchTerm;

  /// Page size.
  final int limit;

  /// Optional pagination cursor (e.g., created_at timestamp or offset).
  final String? cursor;
}

/// A page of quotes plus pagination metadata.
class QuotePage {
  const QuotePage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<Quote> items;
  final bool hasMore;
  final String? nextCursor;
}

/// Abstraction over quote data access.
///
/// A concrete implementation wraps Supabase (or another backend)
/// and provides pagination, filtering, and daily-quote logic. Keeping this
/// as an interface helps maintain a clean separation between presentation
/// and data access layers.
abstract class QuoteService {
  /// Fetch a page of quotes for the main discovery feed.
  Future<QuotePage> fetchQuotes(QuoteQuery query);

  /// Fetch a single quote by id.
  Future<Quote?> getQuoteById(String id);

  /// The current Quote of the Day.
  Future<Quote?> getQuoteOfTheDay();
}
