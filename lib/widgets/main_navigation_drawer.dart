import 'package:flutter/material.dart';
import 'package:dreamflow_app/screens/missing_persons_screen.dart';
import 'package:dreamflow_app/screens/care_homes_screen.dart';
import 'package:dreamflow_app/screens/donations_screen.dart';
import 'package:dreamflow_app/screens/community_screen.dart';
import 'package:dreamflow_app/screens/profile_screen.dart';

class MainNavigationDrawer extends StatelessWidget {
  const MainNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(
                    Icons.home_filled,
                    size: 35,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'خط نجاة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'معاً لحماية المجتمع',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _DrawerItem(
            icon: Icons.home,
            title: 'الرئيسية',
            onTap: () => Navigator.pop(context),
          ),
          _DrawerItem(
            icon: Icons.report,
            title: 'البلاغات',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MissingPersonsScreen()),
              );
            },
          ),
          _DrawerItem(
            icon: Icons.location_city,
            title: 'دور الرعاية',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CareHomesScreen()),
              );
            },
          ),
          _DrawerItem(
            icon: Icons.volunteer_activism,
            title: 'التبرع',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DonationsScreen()),
              );
            },
          ),
          _DrawerItem(
            icon: Icons.groups,
            title: 'المجتمع',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CommunityScreen()),
              );
            },
          ),
          _DrawerItem(
            icon: Icons.person,
            title: 'حسابي',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          const Divider(),
          _DrawerItem(
            icon: Icons.settings,
            title: 'الإعدادات',
            onTap: () {
              Navigator.pop(context);
              // TODO: إضافة شاشة الإعدادات
            },
          ),
          _DrawerItem(
            icon: Icons.help,
            title: 'المساعدة',
            onTap: () {
              Navigator.pop(context);
              // TODO: إضافة شاشة المساعدة
            },
          ),
          _DrawerItem(
            icon: Icons.info,
            title: 'حول التطبيق',
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'خط نجاة',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(25),
        ),
        child: const Icon(
          Icons.home_filled,
          color: Colors.white,
          size: 30,
        ),
      ),
      children: [
        const Text(
          'تطبيق خط نجاة هو منصة شاملة لربط دور الرعاية بالمجتمع، ويهدف إلى تسهيل عملية الإبلاغ عن المفقودين وتقديم الدعم للمحتاجين.',
        ),
        const SizedBox(height: 16),
        const Text(
          'معاً نحو مجتمع أكثر تضامناً ورعاية.',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }
}