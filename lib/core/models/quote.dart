/// Core domain model representing a quote in QuoteVault.
///
/// This model is intentionally kept independent from the exact
/// Supabase schema, but its fields map 1:1 to the logical `quotes`
/// table used by the app.
class Quote {
  Quote({
    required this.id,
    required this.text,
    required this.author,
    this.category,
    this.createdAt,
    this.isFavorite = false,
  });

  /// UUID of the quote.
  final String id;

  /// Quote content.
  final String text;

  /// Person the quote is attributed to.
  final String author;

  /// Optional category label (e.g., Motivation, Love, Success, Wisdom, Humor).
  final String? category;

  /// Creation timestamp used for ordering/pagination in feeds.
  final DateTime? createdAt;

  /// Whether the current user has favorited the quote.
  ///
  /// This is not stored in the `quotes` table directly; it is derived
  /// from a join with the `favorites` table (or another source).
  final bool isFavorite;

  Quote copyWith({
    String? id,
    String? text,
    String? author,
    String? category,
    DateTime? createdAt,
    bool? isFavorite,
  }) {
    return Quote(
      id: id ?? this.id,
      text: text ?? this.text,
      author: author ?? this.author,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
