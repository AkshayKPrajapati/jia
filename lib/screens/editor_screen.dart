import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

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

  final picker = ImagePicker();

  String category = 'Personal';
  String? imagePath;

  bool saving = false;

  final categories = ['Personal', 'Study', 'Work', 'Travel', 'Family', 'Other'];

  @override
  void initState() {
    super.initState();

    if (widget.diary != null) {
      titleController.text = widget.diary!.title;
      contentController.text = widget.diary!.content;

      category = categories.contains(widget.diary!.category)
          ? widget.diary!.category
          : 'Other';

      imagePath = widget.diary!.imagePath;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final imageDirectory = Directory(p.join(directory.path, 'diary_images'));

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }

      final extension = p.extension(image.path);

      final fileName =
          'diary_${DateTime.now().microsecondsSinceEpoch}$extension';

      final savedImage = await File(image.path)
          .copy(p.join(imageDirectory.path, fileName));

      if (!mounted) return;

      setState(() {
        imagePath = savedImage.path;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Image error: $e')));
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> saveDiary() async {
    if (saving) return;

    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and content are required')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final diary = Diary(
        id: widget.diary?.id,
        title: title,
        content: content,
        category: category,

        // Preserve original date while editing.
        date: widget.diary?.date ?? DateTime.now().toIso8601String(),

        favorite: widget.diary?.favorite ?? 0,
        imagePath: imagePath,
      );

      if (widget.diary == null) {
        await DBHelper.instance.insertDiary(diary);
      } else {
        await DBHelper.instance.updateDiary(diary);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Diary saved successfully!'),
          duration: Duration(seconds: 1),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error saving diary: $e')));
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null && File(imagePath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.diary == null ? 'New Diary' : 'Edit Diary'),
        actions: [
          IconButton(
            onPressed: saving ? null : saveDiary,
            icon: const Icon(Icons.save),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Diary Title...',
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Divider(),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => category = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              TextField(
                controller: contentController,
                minLines: 10,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Write your memories here...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              if (hasImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(
                    File(imagePath!),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() => imagePath = null);
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: saving ? null : showImageOptions,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Add Photo'),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: saving ? null : saveDiary,
                  icon: saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(saving ? 'Saving...' : 'Save Diary'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
