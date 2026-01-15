class Collection {
  Collection({
    required this.id,
    required this.userId,
    required this.name,
    this.createdAt,
    this.quoteCount = 0,
  });

  final String id;
  final String userId;
  final String name;
  final DateTime? createdAt;

  /// Convenience field for displaying how many quotes are in the collection.
  final int quoteCount;

  Collection copyWith({
    String? id,
    String? userId,
    String? name,
    DateTime? createdAt,
    int? quoteCount,
  }) {
    return Collection(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      quoteCount: quoteCount ?? this.quoteCount,
    );
  }
}
