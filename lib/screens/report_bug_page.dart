import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';
import 'package:jia/utils/db_config.dart';

class ReportBugPage extends StatefulWidget {
  const ReportBugPage({super.key});

  @override
  State<ReportBugPage> createState() => _ReportBugPageState();
}

class _ReportBugPageState extends State<ReportBugPage> {
  final controller = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  // Example: 30-12-2026
  String formatDate(DateTime d) => '${two(d.day)}-${two(d.month)}-${d.year}';

  // Example: 02:39:31 PM
  String formatTime(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final amPm = d.hour < 12 ? 'AM' : 'PM';
    return '${two(hour)}:${two(d.minute)}:${two(d.second)} $amPm';
  }

  Future<void> submit() async {
    final text = controller.text.trim();
    final messenger = ScaffoldMessenger.of(context);

    if (text.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Pehle bug likhiye')),
      );
      return;
    }

    setState(() => sending = true);

    try {
      final now = DateTime.now();
      final db = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: DbConfig.url,
      );

      // Step 1: increase the counter safely
      final result = await db
          .ref(DbConfig.bugCounter)
          .runTransaction((current) {
            final last = (current as num?)?.toInt() ?? 0;
            return Transaction.success(last + 1);
          }, applyLocally: false)
          .timeout(const Duration(seconds: 10));

      if (!result.committed) {
        throw Exception('Counter not updated');
      }

      // Step 2: save the report under that number
      final number = (result.snapshot.value as num).toInt();
      final id = 'bug${two(number)}';

      await db
          .ref(DbConfig.bugReports)
          .child(id)
          .set({
            'message': text,
            'date': formatDate(now),
            'time': formatTime(now),
          })
          .timeout(const Duration(seconds: 10));

      AppLogger.success('Bug report saved: $id');
      messenger.showSnackBar(const SnackBar(content: Text('Report bhej di')));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      AppLogger.error('Save failed: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Confirm nahi hua, internet check karo')),
      );
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('Report a Bug'),
        backgroundColor: AppColors.lightPink,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: controller,
            maxLines: 8,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Kya problem aa rahi hai?',
              filled: true,
              fillColor: AppColors.white,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: sending ? null : submit,
            style: FilledButton.styleFrom(backgroundColor: AppColors.pink),
            child: Text(sending ? 'Bhej rahe hain...' : 'Submit'),
          ),
        ],
      ),
    );
  }
}
