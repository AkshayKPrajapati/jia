import 'dart:convert';

import 'package:jia/models/diary.dart';
import 'package:material_ui/material_ui.dart';

Widget diaryImage(Diary diary) {
  final path = diary.imagePath;

  if (path != null && path.startsWith('diary_image_base64:')) {
    try {
      final encoded = path.substring('diary_image_base64:'.length);

      final bytes = base64Decode(encoded);

      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(bytes, width: 60, height: 60, fit: BoxFit.cover),
      );
    } catch (_) {}
  }

  return const CircleAvatar(child: Icon(Icons.menu_book));
}
