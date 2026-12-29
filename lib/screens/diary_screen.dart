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
    final data = favoritesOnly
        ? await DBHelper.instance.getFavorites()
        : await DBHelper.instance.getAllDiaries();

    if (!mounted) return;

    setState(() => diaries = data);
  }

  Future<void> search(String value) async {
    final data = value.isEmpty
        ? (favoritesOnly
            ? await DBHelper.instance.getFavorites()
            : await DBHelper.instance.getAllDiaries())
        : await DBHelper.instance.searchDiary(value);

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
      MaterialPageRoute(
        builder: (_) => EditorScreen(diary: diary),
      ),
    );

    await loadData();
  }

  Future<void> deleteDiary(int id) async {
    await DBHelper.instance.deleteDiary(id);
    await loadData();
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
      ),
    );

    await loadData();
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Diary',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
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
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            Row(
              children: [
                const Text('Your Entries'),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      favoritesOnly = !favoritesOnly;
                    });
                    search(searchController.text);
                  },
                  icon: Icon(
                    favoritesOnly
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  label: Text(
                    favoritesOnly ? 'All' : 'Favorites',
                  ),
                ),
              ],
            ),

            Expanded(
              child: diaries.isEmpty
                  ? const Center(
                      child: Text('No diary entries found'),
                    )
                  : ListView.builder(
                      itemCount: diaries.length,
                      itemBuilder: (context, index) {
                        final diary = diaries[index];

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.all(12),
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xffEEE8FF),
                              child: Icon(
                                Icons.menu_book,
                                color: Colors.deepPurple,
                              ),
                            ),
                            title: Text(
                              diary.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  diary.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  diary.category,
                                  style: const TextStyle(
                                    color: Colors.deepPurple,
                                  ),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await openEditor(diary);
                                } else if (value == 'delete') {
                                  await deleteDiary(diary.id!);
                                } else if (value == 'favorite') {
                                  await toggleFavorite(diary);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'favorite',
                                  child: Text('Favorite'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}