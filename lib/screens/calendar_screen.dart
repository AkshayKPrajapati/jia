import 'dart:io';

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/diary.dart';
import 'editor_screen.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime focusedDay = DateTime.now();
  DateTime selectedDay = DateTime.now();

  List<Diary> diaries = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);

    try {
      final data = await DBHelper.instance.getAllDiaries();

      if (!mounted) return;

      setState(() {
        diaries = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading diary: $e')));
    }
  }

  List<Diary> get selectedEntries {
    return diaries.where((diary) {
      final date = DateTime.tryParse(diary.date);

      if (date == null) return false;

      return isSameDay(date, selectedDay);
    }).toList();
  }

  List<Diary> getEventsForDay(DateTime day) {
    return diaries.where((diary) {
      final date = DateTime.tryParse(diary.date);

      if (date == null) return false;

      return isSameDay(date, day);
    }).toList();
  }

  Future<void> openDiary(Diary diary) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(diary: diary)),
    );

    await loadData();
  }

  Widget diaryCard(Diary diary) {
    final hasImage =
        diary.imagePath != null && File(diary.imagePath!).existsSync();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(diary.imagePath!),
                  width: 55,
                  height: 55,
                  fit: BoxFit.cover,
                ),
              )
            : const CircleAvatar(
                backgroundColor: Color(0xffEEE8FF),
                child: Icon(Icons.menu_book, color: Colors.deepPurple),
              ),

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
              style: const TextStyle(color: Colors.deepPurple),
            ),

            Text(
              DateFormat('hh:mm a').format(DateTime.parse(diary.date)),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),

        onTap: () => openDiary(diary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              'Diary Calendar',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            const Text(
              'Explore your memories by date.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 15),

            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),

                child: TableCalendar<Diary>(
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2100),

                  focusedDay: focusedDay,

                  selectedDayPredicate: (day) {
                    return isSameDay(selectedDay, day);
                  },

                  eventLoader: getEventsForDay,

                  onDaySelected: (selected, focused) {
                    setState(() {
                      selectedDay = selected;
                      focusedDay = focused;
                    });
                  },

                  onPageChanged: (focused) {
                    focusedDay = focused;
                  },

                  calendarStyle: const CalendarStyle(
                    outsideDaysVisible: false,

                    selectedDecoration: BoxDecoration(
                      color: Colors.deepPurple,
                      shape: BoxShape.circle,
                    ),

                    todayDecoration: BoxDecoration(
                      color: Colors.deepPurpleAccent,
                      shape: BoxShape.circle,
                    ),

                    markerDecoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),

                    markersMaxCount: 3,
                  ),

                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    leftChevronIcon: Icon(
                      Icons.chevron_left,
                      color: Colors.deepPurple,
                    ),
                    rightChevronIcon: Icon(
                      Icons.chevron_right,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.deepPurple),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    DateFormat('dd MMMM yyyy').format(selectedDay),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  '${selectedEntries.length} Entries',
                  style: const TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : selectedEntries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.event_note,
                            size: 65,
                            color: Colors.deepPurple,
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'No memories on this date',
                            style: TextStyle(fontSize: 16),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Select another date to explore.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadData,
                      child: ListView.builder(
                        itemCount: selectedEntries.length,
                        itemBuilder: (context, index) {
                          return diaryCard(selectedEntries[index]);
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
