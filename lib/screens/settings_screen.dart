import 'package:flutter/material.dart';

import '../services/pin_service.dart';

class SettingsPage extends StatelessWidget {
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLock;

  const SettingsPage({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
    required this.onLock,
  });

  Future<void> changePin(BuildContext context) async {
    final oldController = TextEditingController();
    final newController = TextEditingController();

    final oldPin = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify Current PIN'),
        content: TextField(
          controller: oldController,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(hintText: 'Current PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, oldController.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (oldPin == null) {
      oldController.dispose();
      newController.dispose();
      return;
    }

    final valid = await PinService.verifyPin(oldPin);

    if (!valid) {
      oldController.dispose();
      newController.dispose();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Incorrect current PIN')));
      return;
    }

    if (!context.mounted) {
      oldController.dispose();
      newController.dispose();
      return;
    }

    final newPin = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set New PIN'),
        content: TextField(
          controller: newController,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(hintText: 'New 4-6 digit PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, newController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newPin != null) {
      if (!RegExp(r'^\d{4,6}$').hasMatch(newPin)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN must contain 4 to 6 digits')),
          );
        }
      } else {
        await PinService.savePin(newPin);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN updated successfully')),
          );
        }
      }
    }

    oldController.dispose();
    newController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),

          const Text(
            'Settings',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 25),

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              subtitle: const Text('Change app appearance'),
              value: darkMode,
              onChanged: onThemeChanged,
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.lock, color: Colors.deepPurple),
              title: const Text('Change PIN'),
              subtitle: const Text('Update your diary password'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => changePin(context),
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Lock Diary'),
              subtitle: const Text('Lock your diary now'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onLock,
            ),
          ),

          const SizedBox(height: 20),

          const ListTile(
            leading: Icon(Icons.storage),
            title: Text('Database'),
            subtitle: Text('SQLite Local Storage'),
          ),

          const ListTile(
            leading: Icon(Icons.privacy_tip),
            title: Text('Privacy'),
            subtitle: Text('Local device storage'),
          ),

          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('App Version'),
            subtitle: Text('My Personal Diary v2.0'),
          ),
        ],
      ),
    );
  }
}
