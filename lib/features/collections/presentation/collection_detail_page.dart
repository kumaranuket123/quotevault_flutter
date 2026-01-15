import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/core/models/collection.dart';
import 'package:quotevault/core/models/quote.dart';
import 'package:quotevault/core/services/favorites_collections_service.dart';
import 'package:quotevault/features/auth/application/auth_providers.dart';

import 'collections_page.dart';

final collectionQuotesProvider = StreamProvider.family<List<Quote>, String>((ref, collectionId) {
  final service = ref.watch(collectionsServiceProvider);
  return service.watchCollectionQuotes(collectionId);
});

class CollectionDetailPage extends ConsumerWidget {
  const CollectionDetailPage({super.key, required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotesAsync = ref.watch(collectionQuotesProvider(collection.id));
    final user = ref.watch(currentUserProvider);

    final collectionsService = ref.read(collectionsServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete collection',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete collection?'),
                  content: Text(
                    'Are you sure you want to delete "${collection.name}"? '
                    'This will remove all quotes from this collection.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirm != true) return;

              try {
                await collectionsService.deleteCollection(collection.id);

                // Force the collections list to refresh so the deleted
                // collection disappears from the UI.
                ref.invalidate(collectionsProvider);

                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Collection deleted.'),
                    ),
                  );
                }
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to delete collection.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: quotesAsync.when(
        data: (quotes) {
          if (quotes.isEmpty) {
            return const Center(
              child: Text('No quotes in this collection yet.'),
            );
          }

          final collectionsService = ref.read(collectionsServiceProvider);

          return ListView.builder(
            itemCount: quotes.length,
            itemBuilder: (context, index) {
              final quote = quotes[index];
              return ListTile(
                title: Text(quote.text),
                subtitle: Text(quote.author),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Remove from collection',
                  onPressed: () async {
                    try {
                      await collectionsService.removeQuoteFromCollection(
                        collectionId: collection.id,
                        quoteId: quote.id,
                      );

                      // Force refresh of the quotes stream for this collection.
                      ref.invalidate(collectionQuotesProvider(collection.id));

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Removed from collection.'),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to remove from collection.'),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('Error loading quotes: ${error.toString()}'),
        ),
      ),
    );
  }
}
