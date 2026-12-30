import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';

class CalendarTab extends StatelessWidget {
  const CalendarTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightPink,
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: AppColors.lightPink,
      ),
      body: CalendarDatePicker(
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2050),
        onDateChanged: (date) => AppLogger.info('Date selected: $date'),
      ),
    );
  }
}
