import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/core/models/quote.dart';
import 'package:quotevault/features/auth/application/auth_providers.dart';
import 'package:quotevault/features/quotes/presentation/quotes_page.dart'
    show QuoteListItem;

final favoritesProvider = StreamProvider<List<Quote>>((ref) {
  final user = ref.watch(currentUserProvider);
  final service = ref.watch(favoriteServiceProvider);
  final userId = user?.id;
  if (userId == null) {
    return const Stream.empty();
  }
  return service.watchFavorites(userId);
});

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return favoritesAsync.when(
      data: (quotes) {
        if (quotes.isEmpty) {
          return const Center(
            child: Text('You have no favorite quotes yet.'),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            // Simply re-subscribe; Riverpod will refresh the stream source.
            ref.invalidate(favoritesProvider);
          },
          child: ListView.builder(
            itemCount: quotes.length,
            itemBuilder: (context, index) {
              final quote = quotes[index];
              final userId = ref.watch(currentUserProvider)?.id;
              return QuoteListItem(
                quote: quote,
                onRemoveFromFavorites: userId == null
                    ? null
                    : () async {
                        final favService = ref.read(favoriteServiceProvider);
                        await favService.setFavorite(
                          userId: userId,
                          quoteId: quote.id,
                          isFavorite: false,
                        );
                        ref.invalidate(favoritesProvider);
                      },
                onAddToCollection: () async {
                  final user = ref.read(currentUserProvider);
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sign in to use collections.'),
                      ),
                    );
                    return;
                  }

                  final collectionsService =
                      ref.read(collectionsServiceProvider);
                  final collectionsStream =
                      collectionsService.watchCollections(user.id);
                  final collections = await collectionsStream.first;

                  if (collections.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No collections yet. Create one from the Collections tab.',
                        ),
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
                              onPressed: () =>
                                  Navigator.of(context).pop(c.id),
                              child: Text(c.name),
                            ),
                        ],
                      );
                    },
                  );

                  if (selectedId == null) return;

                  try {
                    await collectionsService.addQuoteToCollection(
                      collectionId: selectedId,
                      quoteId: quote.id,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to collection.')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Failed to add quote to collection.')),
                    );
                  }
                },
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text('Error loading favorites: ${error.toString()}'),
      ),
    );
  }
}
