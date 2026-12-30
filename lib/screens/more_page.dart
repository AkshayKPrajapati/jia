import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';

import 'report_bug_page.dart';

class MorePage extends StatefulWidget {
  const MorePage({super.key});

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  ThemeMode selectedMode = ThemeMode.system;

  final List<_MenuSection> sections = [
    _MenuSection(
      title: 'Preferences',
      items: [
        _MenuItem(title: 'Notification', icon: Icons.notifications_none),
        _MenuItem(
          title: 'Daily Inspiration',
          icon: Icons.auto_awesome_outlined,
        ),
      ],
    ),

    _MenuSection(
      title: 'Appearance',
      items: [
        _MenuItem(
          title: 'Mode',
          icon: Icons.dark_mode_outlined,
          isThemeSelector: true,
        ),
      ],
    ),

    _MenuSection(
      title: 'Data & Backup',
      items: [
        _MenuItem(title: 'Backup & Restore', icon: Icons.backup_outlined),
        _MenuItem(title: 'Export', icon: Icons.file_download_outlined),
      ],
    ),

    _MenuSection(
      title: 'Settings',
      items: [
        _MenuItem(title: 'General Settings', icon: Icons.settings_outlined),
      ],
    ),

    _MenuSection(
      title: 'Help & Support',
      items: [
        _MenuItem(title: 'FAQ', icon: Icons.help_outline),
        _MenuItem(
          title: 'Customer Support',
          icon: Icons.support_agent_outlined,
        ),
        _MenuItem(title: 'Report a Bug', icon: Icons.bug_report_outlined),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,

      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: AppColors.lightPink,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          ...sections.map(_buildSection),

          const SizedBox(height: 32),

          _buildAppInfo(),
        ],
      ),
    );
  }

  // Section Widget
  Widget _buildSection(_MenuSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
          child: Text(
            section.title,
            style: const TextStyle(
              color: AppColors.pink,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Card(
          color: AppColors.white,
          elevation: 1,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,

          child: Column(
            children: [
              for (int i = 0; i < section.items.length; i++) ...[
                _buildMenuItem(section.items[i]),

                if (i != section.items.length - 1)
                  const Divider(height: 1, indent: 56, color: AppColors.grey),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // Menu Item Widget
  Widget _buildMenuItem(_MenuItem item) {
    if (item.isThemeSelector) {
      return _buildThemeSelector(item);
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),

      leading: Icon(item.icon, color: AppColors.pink, size: 22),

      title: Text(
        item.title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),

      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),

      onTap: () => _handleMenuTap(item.title),
    );
  }

  // Theme Selector
  Widget _buildThemeSelector(_MenuItem item) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),

      leading: Icon(item.icon, color: AppColors.pink),

      title: Text(item.title),

      subtitle: Text(_themeName(selectedMode)),

      trailing: PopupMenuButton<ThemeMode>(
        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),

        onSelected: (mode) {
          setState(() {
            selectedMode = mode;
          });

          AppLogger.info('Theme changed: ${_themeName(mode)}');
        },

        itemBuilder: (context) => const [
          PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
          PopupMenuItem(value: ThemeMode.dark, child: Text('Night')),
          PopupMenuItem(value: ThemeMode.system, child: Text('System')),
        ],
      ),
    );
  }

  // Theme Name
  String _themeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';

      case ThemeMode.dark:
        return 'Night';

      case ThemeMode.system:
        return 'System';
    }
  }

  // Menu Navigation
  void _handleMenuTap(String title) {
    AppLogger.info('$title clicked');

    switch (title) {
      case 'Report a Bug':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReportBugPage()),
        );
        break;

      default:
        AppLogger.info('$title page is not implemented yet');
    }
  }

  // App Information Footer
  Widget _buildAppInfo() {
    return Column(
      children: [
        const Icon(Icons.favorite_rounded, color: AppColors.pink, size: 30),

        const SizedBox(height: 8),

        const Text(
          'JiaOnline',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.pink,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'akshayprajapatipro@gmail.com',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 10),

        const Text(
          'Version 1.0.1  •  Build 11',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 8),

        const Text(
          'Made with ♥',
          style: TextStyle(fontSize: 11, color: AppColors.grey),
        ),
      ],
    );
  }
}

// Section Model
class _MenuSection {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({required this.title, required this.items});
}

// Menu Item Model
class _MenuItem {
  final String title;
  final IconData icon;
  final bool isThemeSelector;

  const _MenuItem({
    required this.title,
    required this.icon,
    this.isThemeSelector = false,
  });
}
