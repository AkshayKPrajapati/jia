import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:jia/utils/app_colors.dart';
import 'package:jia/utils/app_logger.dart';

import 'firebase_options.dart';
import 'screens/budget_page.dart';
import 'screens/calendar_page.dart';
import 'screens/diary_page.dart';
import 'screens/more_page.dart';
import 'screens/new_entry_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AppLogger.success('App started');
  runApp(const MyApp());
}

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          AppLogger.warning('Add button pressed');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NewEntryPage()),
          );
        },
        shape: const CircleBorder(),
        backgroundColor: AppColors.pink,
        foregroundColor: AppColors.white,
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 72,
        padding: EdgeInsets.zero,
        color: AppColors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            navItem(Icons.menu_book_rounded, 'Diary', 0),
            navItem(Icons.calendar_month_rounded, 'Calendar', 1),
            const SizedBox(width: 72),
            navItem(Icons.account_balance_wallet_rounded, 'Budget', 2),
            navItem(Icons.menu_rounded, 'More', 3),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String title, int index) {
    final color = selectedIndex == index ? AppColors.pink : AppColors.grey;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => selectedIndex = index);
          AppLogger.info('$title tab opened');
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            Text(title, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
