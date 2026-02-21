import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'new_post_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onPostSuccess() {
    setState(() {
      _currentIndex = 0; // Go back to feed after posting
    });
  }

  @override
  Widget build(BuildContext context) {
    // We recreate the list to pass the callback.
    // Since NewPostScreen is stateful, we might want to keep it alive or not.
    // Using IndexedStack with const widgets is tricky if we need callbacks.
    // But here NewPostScreen is created with the callback.
    final List<Widget> screens = [
      const FeedScreen(),
      NewPostScreen(onPostSuccess: _onPostSuccess),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            activeIcon: Icon(Icons.add_box),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
