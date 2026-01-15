import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/mission_screen.dart';
import 'screens/rewards_screen.dart';

void main() {
  runApp(const WalkQuestApp());
}

class WalkQuestApp extends StatefulWidget {
  const WalkQuestApp({super.key});

  @override
  State<WalkQuestApp> createState() => _WalkQuestAppState();
}

class _WalkQuestAppState extends State<WalkQuestApp> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    MapScreen(),
    MissionScreen(),
    const RewardsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map),
              label: "Map",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.flag),
              label: "Missions",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.stars),
              label: "Rewards",
            ),
          ],
        ),
      ),
    );
  }
}
