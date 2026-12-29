import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

  Uint8List? imageBytes;

  bool saving = false;
  bool pickingImage = false;

  final categories = ['Personal', 'Study', 'Work', 'Travel', 'Family', 'Other'];

  static const String imagePrefix = 'diary_image_base64:';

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

      loadExistingImage();
    }
  }

  // Load existing Base64 image
  void loadExistingImage() {
    if (imagePath == null) return;

    if (imagePath!.startsWith(imagePrefix)) {
      try {
        final encoded = imagePath!.substring(imagePrefix.length);
        imageBytes = base64Decode(encoded);
      } catch (e) {
        debugPrint('Image decode error: $e');
      }
    }
  }

  // Pick image from gallery or camera
  Future<void> pickImage(ImageSource source) async {
    if (pickingImage) return;

    setState(() => pickingImage = true);

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 65,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;

        imagePath = imagePrefix + base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Image error: $e')));
    } finally {
      if (mounted) {
        setState(() => pickingImage = false);
      }
    }
  }

  // Image options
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

  // Remove image
  void removeImage() {
    setState(() {
      imagePath = null;
      imageBytes = null;
    });
  }

  // Save diary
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
        const SnackBar(content: Text('Diary saved successfully!')),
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
              // Diary title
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

              // Category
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

              // Diary content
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

              // Image preview
              if (imageBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),

                  child: Image.memory(
                    imageBytes!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,

                  child: TextButton.icon(
                    onPressed: removeImage,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // Add image
              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: saving || pickingImage ? null : showImageOptions,

                  icon: const Icon(Icons.add_a_photo),

                  label: Text(pickingImage ? 'Loading Image...' : 'Add Photo'),
                ),
              ),

              const SizedBox(height: 15),

              // Save button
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
