import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';

import 'report_bug_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: AppColors.lightPink,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          section('Account', [item(Icons.person_outline, 'Profile')]),
          section('Security', [item(Icons.lock_outline, 'App Lock')]),
          section('Help & Support', [
            item(
              Icons.bug_report_outlined,
              'Report a Bug',
              onTap: () {
                AppLogger.info('Report a Bug opened');
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportBugPage()),
                );
              },
            ),
            item(Icons.help_outline, 'Support & FAQ'),
          ]),
          section('App Info', [item(Icons.info_outline, 'About')]),
        ],
      ),
    );
  }

  // Section heading + card
  Widget section(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.pink,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          color: AppColors.white,
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(children: items),
        ),
      ],
    );
  }

  // Single row
  Widget item(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.pink),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
      onTap: onTap ?? () => AppLogger.info('$title clicked'),
    );
  }
}
