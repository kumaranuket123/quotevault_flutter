import 'package:flutter/material.dart';

import 'package:quotevault/features/quotes/presentation/quotes_page.dart';
import 'package:quotevault/features/collections/presentation/collections_page.dart';
import 'package:quotevault/features/favorites/presentation/favorites_page.dart';
import 'package:quotevault/features/settings/presentation/settings_page.dart';

/// Top-level home shell for QuoteVault.
///
/// Hosts bottom navigation between the main feature areas described in
/// the README and WARP.md (quotes, collections, favorites, settings).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static final _pages = <Widget>[
    const QuotesPage(),
    const CollectionsPage(),
    const FavoritesPage(),
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(_selectedIndex)),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: 0.6),
        showUnselectedLabels: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.format_quote_outlined),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_special_outlined),
            label: 'Collections',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return 'Discover Quotes';
      case 1:
        return 'Collections';
      case 2:
        return 'Favorites';
      case 3:
        return 'Settings';
      default:
        return 'QuoteVault';
    }
  }
}
