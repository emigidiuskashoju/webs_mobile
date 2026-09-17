import 'package:flutter/material.dart';

import '../features/devices/devices_screen.dart';
import '../features/finding/finding_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/profile_screen.dart';

class WebsAppShell
    extends StatefulWidget {
  const WebsAppShell({
    super.key,
  });

  @override
  State<WebsAppShell>
      createState() =>
          _WebsAppShellState();
}

class _WebsAppShellState
    extends State<WebsAppShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    DevicesScreen(),
    FindingScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar:
          NavigationBar(
        selectedIndex:
            _currentIndex,
        onDestinationSelected:
            (index) {
          setState(() {
            _currentIndex =
                index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
            ),
            selectedIcon:
                Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.devices_outlined,
            ),
            selectedIcon:
                Icon(Icons.devices),
            label: 'Devices',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.radar_outlined,
            ),
            selectedIcon:
                Icon(Icons.radar),
            label: 'Finding',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
            ),
            selectedIcon:
                Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}