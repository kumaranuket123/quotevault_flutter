import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quotevault/core/models/collection.dart';
import 'package:quotevault/features/auth/application/auth_providers.dart';
import 'package:quotevault/features/collections/presentation/collection_detail_page.dart';

final collectionsProvider = StreamProvider<List<Collection>>((ref) {
  final user = ref.watch(currentUserProvider);
  final service = ref.watch(collectionsServiceProvider);
  final userId = user?.id;
  if (userId == null) {
    return const Stream.empty();
  }
  return service.watchCollections(userId);
});

class CollectionsPage extends ConsumerWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(collectionsProvider);

    return Scaffold(
      body: collectionsAsync.when(
        data: (collections) {
          if (collections.isEmpty) {
            return const Center(
              child: Text('No collections yet. Create your first one!'),
            );
          }
          return ListView.builder(
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final collection = collections[index];
              return ListTile(
                title: Text(collection.name),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CollectionDetailPage(
                        collection: collection,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('Error loading collections: ${error.toString()}'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final name = await showDialog<String>(
            context: context,
            builder: (context) {
              final controller = TextEditingController();
              return AlertDialog(
                title: const Text('New collection'),
                content: TextField(
                  controller: controller,
                  decoration:
                      const InputDecoration(labelText: 'Collection name'),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(controller.text.trim());
                    },
                    child: const Text('Create'),
                  ),
                ],
              );
            },
          );

          if (name != null && name.isNotEmpty) {
            final user = ref.read(currentUserProvider);
            final service = ref.read(collectionsServiceProvider);
            final userId = user?.id;
            if (userId != null) {
              await service.createCollection(userId: userId, name: name);
            }
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
