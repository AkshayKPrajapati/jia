import 'package:flutter/widgets.dart';
import 'package:jia/screens/budget_page.dart';
import 'package:jia/screens/calendar_page.dart';
import 'package:jia/screens/diary_page.dart';
import 'package:jia/screens/more_page.dart';
import 'package:jia/screens/new_entry_page.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';
import 'package:material_ui/material_ui.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Diary',
      theme: ThemeData(colorSchemeSeed: AppColors.pink),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final pages = const [DiaryPage(), CalendarTab(), BudgetPage(), MorePage()];

  void openNewEntry() {
    AppLogger.warning('Add button pressed');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewEntryPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: openNewEntry,
        shape: const CircleBorder(),
        backgroundColor: AppColors.pink,
        foregroundColor: AppColors.white,
        elevation: 4,
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 72,
        padding: EdgeInsets.zero,
        color: AppColors.white,
        elevation: 12,
        shadowColor: AppColors.pink,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            navItem(Icons.menu_book_rounded, 'Diary', 0),
            navItem(Icons.calendar_month_rounded, 'Calendar', 1),
            const SizedBox(width: 72), // space for + button
            navItem(Icons.account_balance_wallet_rounded, 'Budget', 2),
            navItem(Icons.menu_rounded, 'More', 3),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String title, int index) {
    final selected = selectedIndex == index;
    final color = selected ? AppColors.pink : AppColors.grey;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => selectedIndex = index);
          AppLogger.info('$title tab opened');
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.softPink : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
