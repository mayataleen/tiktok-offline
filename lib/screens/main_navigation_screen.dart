import 'package:flutter/material.dart';
import 'video_feed_screen.dart';
import 'saved_videos_screen.dart';
import 'liked_videos_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final GlobalKey<LikedVideosScreenState> _likedKey = GlobalKey<LikedVideosScreenState>();
  final GlobalKey<SavedVideosScreenState> _savedKey = GlobalKey<SavedVideosScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const VideoFeedScreen(),
          LikedVideosScreen(key: _likedKey),
          SavedVideosScreen(key: _savedKey),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _currentIndex == 0 
              ? Colors.black.withOpacity(0.7) 
              : Colors.black,
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            final previousIndex = _currentIndex;
            setState(() {
              _currentIndex = index;
            });
            // Refresh saved/liked screens when navigating to them
            if (index == 1 && previousIndex != 1) {
              // Liked videos - trigger refresh
              Future.delayed(const Duration(milliseconds: 200), () {
                _likedKey.currentState?.refresh();
              });
            } else if (index == 2 && previousIndex != 2) {
              // Saved videos - trigger refresh
              Future.delayed(const Duration(milliseconds: 200), () {
                _savedKey.currentState?.refresh();
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.purple,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Liked',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

