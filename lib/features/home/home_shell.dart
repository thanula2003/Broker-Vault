import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../listings/listings_screen.dart';
import '../profile/profile_screen.dart';
import '../property/property_form_screen.dart';
import '../../l10n/l10n_ext.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});
  final User user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openAdd() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PropertyFormScreen(userUid: widget.user.uid)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          ListingsScreen(userUid: widget.user.uid),
          ListingsScreen(userUid: widget.user.uid, favoritesOnly: true),
          ProfileScreen(user: widget.user),
        ],
      ),
      floatingActionButton: _index == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAdd,
              icon: const Icon(Icons.add_home_work_rounded),
              label: Text(l.addProperty, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.navListings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: l.navFavorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l.navProfile,
          ),
        ],
      ),
    );
  }
}
