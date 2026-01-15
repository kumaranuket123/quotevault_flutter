import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:quotevault/core/models/quote.dart';
import 'package:quotevault/core/services/quote_service.dart';
import 'package:quotevault/core/services/favorites_collections_service.dart';
import 'package:quotevault/features/auth/application/auth_providers.dart';
import 'package:quotevault/features/quotes/presentation/quote_card_share_page.dart';

final quoteFeedControllerProvider =
    StateNotifierProvider<QuoteFeedController, QuoteFeedState>((ref) {
  final quoteService = ref.watch(quoteServiceProvider);
  final favoriteService = ref.watch(favoriteServiceProvider);
  final user = ref.watch(currentUserProvider);
  return QuoteFeedController(
    quoteService: quoteService,
    favoriteService: favoriteService,
    userId: user?.id,
  );
});

class QuoteFeedState {
  const QuoteFeedState({
    required this.quotes,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    this.category,
    this.searchTerm,
    this.nextCursor,
    this.error,
  });

  factory QuoteFeedState.initial() => const QuoteFeedState(
        quotes: <Quote>[],
        isLoading: false,
        isLoadingMore: false,
        hasMore: true,
      );

  final List<Quote> quotes;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? category;
  final String? searchTerm;
  final String? nextCursor;
  final Object? error;

  QuoteFeedState copyWith({
    List<Quote>? quotes,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? category,
    String? searchTerm,
    String? nextCursor,
    Object? error,
  }) {
    return QuoteFeedState(
      quotes: quotes ?? this.quotes,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      category: category ?? this.category,
      searchTerm: searchTerm ?? this.searchTerm,
      nextCursor: nextCursor ?? this.nextCursor,
      error: error,
    );
  }
}

class QuoteFeedController extends StateNotifier<QuoteFeedState> {
  QuoteFeedController({
    required QuoteService quoteService,
    required FavoriteService favoriteService,
    required this.userId,
  })  : _quoteService = quoteService,
        _favoriteService = favoriteService,
        super(QuoteFeedState.initial()) {
    loadInitial();
  }

  final QuoteService _quoteService;
  final FavoriteService _favoriteService;
  final String? userId;

  bool get _canLoadMore => !state.isLoadingMore && state.hasMore;

  Future<void> loadInitial() async {
    debugPrint('[QuoteFeedController.loadInitial] '
        'category=${state.category}, searchTerm="${state.searchTerm}"');
    state = state.copyWith(isLoading: true, error: null);
    try {
      final page = await _quoteService.fetchQuotes(
        QuoteQuery(
          category: state.category,
          searchTerm: state.searchTerm,
          limit: 20,
        ),
      );
      if (!mounted) return;
      state = state.copyWith(
        quotes: page.items,
        hasMore: page.hasMore,
        nextCursor: page.nextCursor,
        isLoading: false,
      );
      debugPrint('[QuoteFeedController.loadInitial] '
          'loaded=${page.items.length}, hasMore=${page.hasMore}');
    } catch (e, st) {
      debugPrint('[QuoteFeedController.loadInitial] error: $e');
      debugPrint(st.toString());
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  Future<void> loadMore() async {
    if (!_canLoadMore || state.isLoading) return;
    debugPrint('[QuoteFeedController.loadMore] '
        'currentCount=${state.quotes.length}, cursor=${state.nextCursor}');
    state = state.copyWith(isLoadingMore: true, error: null);
    try {
      final page = await _quoteService.fetchQuotes(
        QuoteQuery(
          category: state.category,
          searchTerm: state.searchTerm,
          limit: 20,
          cursor: state.nextCursor,
        ),
      );
      state = state.copyWith(
        quotes: [...state.quotes, ...page.items],
        hasMore: page.hasMore,
        nextCursor: page.nextCursor,
        isLoadingMore: false,
      );
      debugPrint('[QuoteFeedController.loadMore] '
          'loadedMore=${page.items.length}, total=${state.quotes.length}, '
          'hasMore=${page.hasMore}');
    } catch (e, st) {
      debugPrint('[QuoteFeedController.loadMore] error: $e');
      debugPrint(st.toString());
      state = state.copyWith(isLoadingMore: false, error: e);
    }
  }

  void setCategory(String? category) {
    debugPrint('[QuoteFeedController.setCategory] category=$category');
    state = state.copyWith(category: category);
    loadInitial();
  }

  void setSearchTerm(String term) {
    debugPrint('[QuoteFeedController.setSearchTerm] term="$term"');
    state = state.copyWith(searchTerm: term);
    loadInitial();
  }

  Future<void> toggleFavorite(Quote quote) async {
    if (userId == null) {
      debugPrint('[QuoteFeedController.toggleFavorite] userId is null; ignoring');
      return;
    }

    final newValue = !quote.isFavorite;
    debugPrint('[QuoteFeedController.toggleFavorite] '
        'quoteId=${quote.id}, newValue=$newValue');

    // Optimistic UI update.
    state = state.copyWith(
      quotes: [
        for (final q in state.quotes)
          if (q.id == quote.id) q.copyWith(isFavorite: newValue) else q,
      ],
    );

    try {
      await _favoriteService.setFavorite(
        userId: userId!,
        quoteId: quote.id,
        isFavorite: newValue,
      );
    } catch (e, st) {
      debugPrint('[QuoteFeedController.toggleFavorite] error: $e');
      debugPrint(st.toString());
      // Roll back on error.
      state = state.copyWith(
        quotes: [
          for (final q in state.quotes)
            if (q.id == quote.id) q.copyWith(isFavorite: !newValue) else q,
        ],
      );
    }
  }
}

class QuotesPage extends ConsumerStatefulWidget {
  const QuotesPage({super.key});

  @override
  ConsumerState<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends ConsumerState<QuotesPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(quoteFeedControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quoteFeedControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(quoteFeedControllerProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search quotes or authors',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (value) {
                      ref
                          .read(quoteFeedControllerProvider.notifier)
                          .setSearchTerm(value.trim());
                    },
                  ),
                  const SizedBox(height: 12),
                  _CategoryChips(
                    selected: state.category,
                    onSelected: (category) {
                      ref
                          .read(quoteFeedControllerProvider.notifier)
                          .setCategory(category);
                    },
                  ),
                ],
              ),
            ),
          ),
          if (state.isLoading && state.quotes.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.error != null && state.quotes.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Failed to load quotes'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => ref
                          .read(quoteFeedControllerProvider.notifier)
                          .loadInitial(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (state.quotes.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('No quotes found. Try a different search or category.')),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= state.quotes.length) {
                    if (!state.hasMore) {
                      return const SizedBox.shrink();
                    }
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final quote = state.quotes[index];
                  final controller =
                      ref.read(quoteFeedControllerProvider.notifier);
                  return QuoteListItem(
                    quote: quote,
                    onAddToFavorites: () => controller.toggleFavorite(quote),
                    onAddToCollection: () => _showAddToCollectionDialog(quote),
                    onShareAsText: () {
                      final text = '"${quote.text}"\n— ${quote.author}';
                      Share.share(text);
                    },
                    onShareAsCard: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => QuoteCardSharePage(quote: quote),
                        ),
                      );
                    },
                  );
                },
                childCount: state.quotes.length + 1,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showAddToCollectionDialog(Quote quote) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      debugPrint('[QuotesPage] addToCollection: no user');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to use collections.')),
      );
      return;
    }

    final collectionsService = ref.read(collectionsServiceProvider);
    final collectionsStream =
        collectionsService.watchCollections(user.id);
    final collections = await collectionsStream.first;

    if (!mounted) return;

    if (collections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No collections yet. Create one from the Collections tab.'),
        ),
      );
      return;
    }

    final selectedId = await showDialog<String?>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Add to collection'),
          children: [
            for (final c in collections)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(c.id),
                child: Text(c.name),
              ),
          ],
        );
      },
    );

    if (selectedId == null || !mounted) return;

    try {
      await collectionsService.addQuoteToCollection(
        collectionId: selectedId,
        quoteId: quote.id,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to collection.')),
      );
    } catch (e, st) {
      debugPrint('[QuotesPage] addQuoteToCollection error: $e');
      debugPrint(st.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add to collection.')),
      );
    }
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  static const _categories = <String>[
    'Motivation',
    'Love',
    'Success',
    'Wisdom',
    'Humor',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          const SizedBox(width: 8),
          ..._categories.map((c) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c),
                selected: selected == c,
                onSelected: (_) => onSelected(c),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class QuoteListItem extends StatelessWidget {
  const QuoteListItem({
    super.key,
    required this.quote,
    this.onAddToFavorites,
    this.onRemoveFromFavorites,
    this.onAddToCollection,
    this.onShareAsText,
    this.onShareAsCard,
  });

  final Quote quote;
  /// Called when the user chooses "Add to favorites" from the popup menu.
  final VoidCallback? onAddToFavorites;
  /// Called when the user chooses "Remove from favorites" from the popup menu.
  final VoidCallback? onRemoveFromFavorites;
  /// Called when the user chooses "Add to collection".
  final VoidCallback? onAddToCollection;
  /// Called when the user chooses "Share as text".
  final VoidCallback? onShareAsText;
  /// Called when the user chooses "Share as a quote card".
  final VoidCallback? onShareAsCard;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '"${quote.text}"',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '- ${quote.author}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontStyle: FontStyle.italic),
                    ),
                    if (quote.category != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          quote.category!,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                  ],
                ),
                if (onAddToFavorites != null ||
                    onRemoveFromFavorites != null ||
                    onAddToCollection != null ||
                    onShareAsText != null ||
                    onShareAsCard != null)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'add_favorite' && !quote.isFavorite) {
                        onAddToFavorites?.call();
                      } else if (value == 'remove_favorite' && quote.isFavorite) {
                        onRemoveFromFavorites?.call();
                      } else if (value == 'add_collection') {
                        onAddToCollection?.call();
                      } else if (value == 'share_text') {
                        onShareAsText?.call();
                      } else if (value == 'share_card') {
                        onShareAsCard?.call();
                      }
                    },
                    itemBuilder: (context) {
                      final items = <PopupMenuEntry<String>>[];

                      if (!quote.isFavorite && onAddToFavorites != null) {
                        items.add(const PopupMenuItem<String>(
                          value: 'add_favorite',
                          child: Text('Add to favorites'),
                        ));
                      }

                      if (quote.isFavorite && onRemoveFromFavorites != null) {
                        items.add(const PopupMenuItem<String>(
                          value: 'remove_favorite',
                          child: Text('Remove from favorites'),
                        ));
                      }

                      if (onAddToCollection != null) {
                        items.add(const PopupMenuItem<String>(
                          value: 'add_collection',
                          child: Text('Add to collection'),
                        ));
                      }

                      if (onShareAsText != null) {
                        items.add(const PopupMenuItem<String>(
                          value: 'share_text',
                          child: Text('Share as text'),
                        ));
                      }

                      if (onShareAsCard != null) {
                        items.add(const PopupMenuItem<String>(
                          value: 'share_card',
                          child: Text('Share as card'),
                        ));
                      }

                      // If no applicable actions, show a disabled info item.
                      if (items.isEmpty) {
                        items.add(const PopupMenuItem<String>(
                          enabled: false,
                          value: 'no_action',
                          child: Text('No actions available'),
                        ));
                      }

                      return items;
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
