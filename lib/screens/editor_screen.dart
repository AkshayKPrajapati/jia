import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/diary.dart';

class EditorScreen extends StatefulWidget {
  final Diary? diary;

  const EditorScreen({super.key, this.diary});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  String category = 'Personal';

  final categories = [
    'Personal',
    'Study',
    'Work',
    'Travel',
    'Family',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.diary != null) {
      titleController.text = widget.diary!.title;
      contentController.text = widget.diary!.content;
      category = widget.diary!.category;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> saveDiary() async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill title and content'),
        ),
      );
      return;
    }

    final diary = Diary(
      id: widget.diary?.id,
      title: title,
      content: content,
      category: category,
      date: DateTime.now().toIso8601String(),
      favorite: widget.diary?.favorite ?? 0,
    );

    if (widget.diary == null) {
      await DBHelper.instance.insertDiary(diary);
    } else {
      await DBHelper.instance.updateDiary(diary);
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.diary == null ? 'New Diary' : 'Edit Diary',
        ),
        actions: [
          IconButton(
            onPressed: saveDiary,
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                hintText: 'Diary Title...',
                border: InputBorder.none,
              ),
            ),

            const Divider(),

            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),

            const SizedBox(height: 15),

            Expanded(
              child: TextField(
                controller: contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Write your memories here...',
                  border: InputBorder.none,
                ),
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: saveDiary,
                icon: const Icon(Icons.save),
                label: const Text('Save Diary'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}