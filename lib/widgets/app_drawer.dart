import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String routeName,
  }) {
    final theme = Theme.of(context);
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isSelected = currentRoute == routeName;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? theme.colorScheme.primary : theme.iconTheme.color,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodyLarge?.color,
        ),
      ),
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primary.withOpacity(0.08),
      onTap: () {
        Navigator.of(context).pop(); // Close drawer
        if (currentRoute != routeName) {
          Navigator.of(context).pushReplacementNamed(routeName);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.currentUser;

    return Drawer(
      child: Column(
        children: [
          // Header showing user info
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            currentAccountPicture: user?.photoUrl.isNotEmpty == true
                ? CircleAvatar(
                    backgroundImage: NetworkImage(user!.photoUrl),
                  )
                : CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Text(
                      user?.displayName.isNotEmpty == true ? user!.displayName[0] : 'S',
                      style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
            accountName: Row(
              children: [
                Expanded(
                  child: Text(
                    user?.displayName ?? 'Student',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (user?.isPro == true)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'PRO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
            accountEmail: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.email ?? 'student@tanios.ai'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.flash_on, size: 14, color: Colors.amber),
                    Text(
                      ' ${StorageService.streak} Days',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(
                      ' ${StorageService.xp} XP',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Navigation Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(context, icon: Icons.dashboard, title: 'Workspace Dashboard', routeName: '/dashboard'),
                _buildMenuItem(context, icon: Icons.chat, title: 'AI Doubt Solver', routeName: '/chat'),
                _buildMenuItem(context, icon: Icons.book, title: 'Smart Study Notes', routeName: '/notes'),
                _buildMenuItem(context, icon: Icons.flash_on, title: 'Revision Sheets', routeName: '/revision'),
                _buildMenuItem(context, icon: Icons.calendar_today, title: 'Timetable Planner', routeName: '/timetable'),
                _buildMenuItem(context, icon: Icons.quiz, title: 'Exam Test Generator', routeName: '/test'),
                _buildMenuItem(context, icon: Icons.archive, title: 'Saved Materials', routeName: '/saved_materials'),
                const Divider(),
                _buildMenuItem(context, icon: Icons.star_border, title: 'Premium Upgrade', routeName: '/subscribe'),
              ],
            ),
          ),
          const Divider(),
          // Logout / Theme toggle footer
          ListTile(
            leading: Icon(
              StorageService.isDarkMode ? Icons.wb_sunny : Icons.nights_stay,
            ),
            title: Text(StorageService.isDarkMode ? 'Light Mode' : 'Dark Mode'),
            onTap: () async {
              await StorageService.setDarkMode(!StorageService.isDarkMode);
              // Simple theme rebuild trigger by navigating to dashboard (re-hydration)
              Navigator.of(context).pushReplacementNamed('/dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await AuthService.logout();
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
