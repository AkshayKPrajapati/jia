import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jia/utils/app_logger.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/home_screen.dart';
import 'screens/diary_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // Chrome Browser
    databaseFactory = databaseFactoryFfiWeb;
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Desktop
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  AppLogger.success('Database ready');
  // Android and iOS: default sqflite factory
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool darkMode = false;

  bool isLocked = false;

  void changeTheme(bool value) {
    setState(() {
      darkMode = value;
    });
  }

  void lockApp() {
    setState(() {
      isLocked = true;
    });
  }

  void unlockApp() {
    setState(() {
      isLocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Diary',

      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xffF7F5FC),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),

      home: isLocked
          ? Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: unlockApp,
                  child: const Text('Unlock Diary'),
                ),
              ),
            )
          : MainScreen(
              darkMode: darkMode,
              onThemeChanged: changeTheme,
              onLock: lockApp,
            ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLock;

  const MainScreen({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
    required this.onLock,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeScreen(),
      const DiaryScreen(),
      const CalendarPage(),
      SettingsPage(
        darkMode: widget.darkMode,
        onThemeChanged: widget.onThemeChanged,
        onLock: widget.onLock,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),

      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(15),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.deepPurple,
          borderRadius: BorderRadius.circular(30),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home, 'Home', 0),
            navItem(Icons.menu_book, 'Diary', 1),
            navItem(Icons.calendar_month, 'Calendar', 2),
            navItem(Icons.settings, 'Settings', 3),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String title, int index) {
    final selected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),

        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),

        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.deepPurple : Colors.white),

            if (selected) ...[
              const SizedBox(width: 5),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
