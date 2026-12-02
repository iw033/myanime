import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/services/auth_service.dart';

/// Drawer to move between Home and Favourites, and to log out.
class AppDrawer extends StatelessWidget {
  /// The route of the page that shows this drawer: '/home' or '/fav'.
  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  void _goTo(BuildContext context, String route) {
    Navigator.pop(context); // close the drawer
    if (route != currentRoute) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser ?? '';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user),
            accountEmail: null,
            currentAccountPicture: CircleAvatar(
              child: Text(user.isEmpty ? '?' : user[0].toUpperCase()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            selected: currentRoute == '/home',
            onTap: () => _goTo(context, '/home'),
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favourites'),
            selected: currentRoute == '/fav',
            onTap: () => _goTo(context, '/fav'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: () {
              Navigator.pop(context);
              // The router redirect sends the user to /login.
              AuthService.instance.logout();
            },
          ),
        ],
      ),
    );
  }
}
