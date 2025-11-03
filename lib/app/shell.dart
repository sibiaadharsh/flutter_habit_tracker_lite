import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/core/theme/theme_provider.dart';

class WalletShell extends StatefulWidget {
  final Widget child;
  const WalletShell({super.key, required this.child});

  @override
  State<WalletShell> createState() => _WalletShellState();
}

class _WalletShellState extends State<WalletShell> {
  int _indexFromLocation(String location) {
    if (location.startsWith('/transactions')) return 1;
    if (location.startsWith('/add')) return 2;
    if (location.startsWith('/categories')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0; // dashboard
  }

  void _onDestinationSelected(int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/transactions');
        break;
      case 2:
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (ctx) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                top: 12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(999)),
                  ),
                  const Text('Quick actions', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.add)),
                    title: const Text('Add transaction'),
                    onTap: () {
                      Navigator.pop(ctx);
                      context.go('/add');
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
        break;
      case 3:
        context.go('/categories');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selectedIndex = _indexFromLocation(location);

    return Consumer(builder: (context, ref, _) {
      return Scaffold(
        body: SafeArea(child: widget.child),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'Transactions'),
            NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Add'),
            NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category), label: 'Categories'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'fab_theme_toggle',
          onPressed: () {
            final mode = ref.read(themeModeProvider);
            final next = mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
            ref.read(themeModeProvider.notifier).update((_) => next);
          },
          icon: const Icon(Icons.brightness_6),
          label: const Text('Theme'),
        ),
      );
    });
  }
}
