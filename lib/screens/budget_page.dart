import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('Budget'),
        backgroundColor: AppColors.lightPink,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            color: AppColors.pink,
            child: ListTile(
              textColor: AppColors.white,
              title: Text('Total Balance'),
              subtitle: Text('₹ 0', style: TextStyle(fontSize: 30)),
            ),
          ),
        ],
      ),
    );
  }
}