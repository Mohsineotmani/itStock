import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/account_screen.dart';

/// Menu latéral gauche pour naviguer et gérer le compte utilisateur.
class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;

  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
  });

  /// Construit le menu latéral avec le logo, les onglets et le bouton Log Out.
  @override
  Widget build(BuildContext context) {
    final email =
        Supabase.instance.client.auth.currentUser?.email ?? 'Utilisateur';

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2563EB)),
            accountName: const Text(
              'ITStock — ENIAD Berkane',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/eniad_logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.school,
                      color: Color(0xFF2563EB),
                      size: 36,
                    );
                  },
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Tableau de bord'),
            selected: currentIndex == 0,
            onTap: () {
              Navigator.pop(context);
              onSelectTab(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: const Text('Inventaire'),
            selected: currentIndex == 1,
            onTap: () {
              Navigator.pop(context);
              onSelectTab(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment_ind),
            title: const Text('Affectations'),
            selected: currentIndex == 2,
            onTap: () {
              Navigator.pop(context);
              onSelectTab(2);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.manage_accounts),
            title: const Text('Gestion compte'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccountScreen()),
              );
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Log Out',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
