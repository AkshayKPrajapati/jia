import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';

class NewEntryPage extends StatelessWidget {
  const NewEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('New Entry'),
        backgroundColor: AppColors.lightPink,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: TextField(
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Aaj kya hua?',
            filled: true,
            fillColor: AppColors.white,
          ),
        ),
      ),
    );
  }
}
