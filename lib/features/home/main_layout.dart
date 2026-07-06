// Flutter material design aur routing k packages.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Ye hamara main layout hai jisme ab 4 tabs hongi (Production Level UI).
// Alternative: Custom navigation bar bhi bana sakte hain but Flutter ka apna kaafi achi performance deta hai.
class MainLayout extends StatelessWidget {
  final Widget child; // Jo page screen par dikhna hai.
  final StatefulNavigationShell navigationShell; // Router ki state.

  const MainLayout({
    super.key, 
    required this.child,
    required this.navigationShell,
  });

  // Tab switch karne ka function.
  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: child, // Main screen content yahan aayega.
      
      // Custom shadow wala Container for Bottom Navigation.
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white, // Navigation bar ka base color.
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05), // Halki si shadow wireframe jesi.
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ]
        ),
        child: BottomNavigationBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onItemTapped,
          // Naye wireframes k mutabiq green active color aur dark grey inactive color.
          selectedItemColor: const Color(0xFF006A4E), // Dark green
          unselectedItemColor: Colors.grey.shade600, // Dark grey
          backgroundColor: Colors.transparent, 
          elevation: 0,
          type: BottomNavigationBarType.fixed, // Taki icons fix rahen aur text dikhe.
          showUnselectedLabels: true, // Labels hamesha dikhenge wireframe ki tarah.
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.call_outlined), // Calls ka naya icon.
              activeIcon: Icon(Icons.call),
              label: 'Calls',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined), // Settings.
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
