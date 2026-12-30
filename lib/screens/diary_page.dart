import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';

class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('Diary'),
        backgroundColor: AppColors.lightPink,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            color: AppColors.white,
            child: ListTile(
              title: Text('29 Dec'),
              subtitle: Text('Aaj ka din accha tha'),
            ),
          ),
          Card(
            color: AppColors.white,
            child: ListTile(
              title: Text('28 Dec'),
              subtitle: Text('Flutter seekha'),
            ),
          ),
        ],
      ),
    );
  }
}
