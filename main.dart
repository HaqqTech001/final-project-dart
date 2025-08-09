import 'package:flutter/material.dart';
import 'package:daily_mood_journal/screens/home_screen.dart';
import 'package:daily_mood_journal/screens/history_screen.dart';
import 'package:daily_mood_journal/screens/stats_screen.dart';
import 'package:daily_mood_journal/db/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.init();
  runApp(const DailyMoodApp());
}

class DailyMoodApp extends StatefulWidget {
  const DailyMoodApp({super.key});

  @override
  State<DailyMoodApp> createState() => _DailyMoodAppState();
}

class _DailyMoodAppState extends State<DailyMoodApp> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    HistoryScreen(),
    StatsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  ThemeData _buildTheme() {
    final base = ThemeData.light();
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFBDE0FE),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6F8FF),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: Color(0xFF6C8EF5),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Mood Journal',
      theme: _buildTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              _pages.elementAt(_selectedIndex),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
          child: PhysicalModel(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            elevation: 6,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.history_outlined),
                    label: 'History',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.bar_chart_outlined),
                    label: 'Stats',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
