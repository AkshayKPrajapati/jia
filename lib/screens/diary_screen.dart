import 'dart:io';

import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/diary.dart';
import 'editor_screen.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  List<Diary> diaries = [];

  final searchController = TextEditingController();

  bool favoritesOnly = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    final data = favoritesOnly
        ? await DBHelper.instance.getFavorites()
        : await DBHelper.instance.getAllDiaries();

    if (!mounted) return;

    setState(() {
      diaries = data;
      isLoading = false;
    });
  }

  Future<void> search(String value) async {
    final data = value.trim().isEmpty
        ? (favoritesOnly
              ? await DBHelper.instance.getFavorites()
              : await DBHelper.instance.getAllDiaries())
        : await DBHelper.instance.searchDiary(value.trim());

    if (!mounted) return;

    setState(() {
      diaries = data.where((d) {
        return !favoritesOnly || d.favorite == 1;
      }).toList();
    });
  }

  Future<void> openEditor([Diary? diary]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(diary: diary)),
    );

    await search(searchController.text);
  }

  Future<void> deleteDiary(Diary diary) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Diary?'),
        content: const Text(
          'Are you sure you want to delete this diary entry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteDiary(diary.id!);
      await search(searchController.text);
    }
  }

  Future<void> toggleFavorite(Diary diary) async {
    await DBHelper.instance.updateDiary(
      Diary(
        id: diary.id,
        title: diary.title,
        content: diary.content,
        category: diary.category,
        date: diary.date,
        favorite: diary.favorite == 1 ? 0 : 1,
        imagePath: diary.imagePath,
      ),
    );

    await search(searchController.text);
  }

  Widget diaryImage(Diary diary) {
    if (diary.imagePath != null && File(diary.imagePath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(diary.imagePath!),
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
      );
    }

    return const CircleAvatar(
      backgroundColor: Color(0xffEEE8FF),
      radius: 28,
      child: Icon(Icons.menu_book, color: Colors.deepPurple),
    );
  }

  Widget diaryCard(Diary diary) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: diaryImage(diary),

        title: Text(
          diary.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),

            Text(diary.content, maxLines: 2, overflow: TextOverflow.ellipsis),

            const SizedBox(height: 5),

            Text(
              diary.category,
              style: const TextStyle(
                color: Colors.deepPurple,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              await openEditor(diary);
            } else if (value == 'delete') {
              await deleteDiary(diary);
            } else if (value == 'favorite') {
              await toggleFavorite(diary);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [Icon(Icons.edit), SizedBox(width: 10), Text('Edit')],
              ),
            ),

            PopupMenuItem(
              value: 'favorite',
              child: Row(
                children: [
                  Icon(
                    diary.favorite == 1
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    diary.favorite == 1 ? 'Remove Favorite' : 'Add Favorite',
                  ),
                ],
              ),
            ),

            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 10),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),

        onTap: () => openEditor(diary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const SizedBox(height: 15),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'My Diary',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),

                IconButton.filled(
                  onPressed: () => openEditor(),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 15),

            TextField(
              controller: searchController,
              onChanged: search,
              decoration: InputDecoration(
                hintText: 'Search diary...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            Row(
              children: [
                const Text(
                  'Your Entries',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const Spacer(),

                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      favoritesOnly = !favoritesOnly;
                    });

                    search(searchController.text);
                  },
                  icon: Icon(
                    favoritesOnly ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  label: Text(favoritesOnly ? 'All Entries' : 'Favorites'),
                ),
              ],
            ),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : diaries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.menu_book,
                            size: 65,
                            color: Colors.deepPurple,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No diary entries found',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () => openEditor(),
                            icon: const Icon(Icons.add),
                            label: const Text('Write Diary'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadData,
                      child: ListView.builder(
                        itemCount: diaries.length,
                        itemBuilder: (context, index) {
                          return diaryCard(diaries[index]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
