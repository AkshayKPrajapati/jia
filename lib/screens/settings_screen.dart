import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            const ListTile(
              leading: Icon(Icons.storage),
              title: Text('Database'),
              subtitle: Text('SQLite Local Storage'),
            ),

            const Divider(),

            const ListTile(
              leading: Icon(Icons.privacy_tip),
              title: Text('Privacy'),
              subtitle: Text('Your data stays on this device.'),
            ),

            const Divider(),

            const ListTile(
              leading: Icon(Icons.info),
              title: Text('About'),
              subtitle: Text('My Diary App Version 1.0'),
            ),
          ],
        ),
      ),
    );
  }
}