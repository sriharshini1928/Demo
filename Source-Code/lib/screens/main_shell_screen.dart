import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import 'activity/activity_screen.dart';
import 'explore/explore_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'requests/request_form_screen.dart';

/// Primary 5-tab Material 3 navigation shell for Servixa.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;
  ServiceCategory? _exploreInitialCategory;
  RequestStatus? _exploreInitialStatus;
  String _exploreInitialQuery = '';
  int _exploreSeed = 0;

  void _openExplore({
    ServiceCategory? category,
    RequestStatus? status,
    String query = '',
  }) {
    setState(() {
      _exploreInitialCategory = category;
      _exploreInitialStatus = status;
      _exploreInitialQuery = query;
      _exploreSeed++;
      _index = 1;
    });
  }

  void _openTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onExploreTap: _openExplore,
        onCreateTap: () => _openTab(2),
        onActivityTap: () => _openTab(3),
      ),
      ExploreScreen(
        key: ValueKey('explore-$_exploreSeed'),
        initialCategory: _exploreInitialCategory,
        initialStatus: _exploreInitialStatus,
        initialQuery: _exploreInitialQuery,
      ),
      RequestFormScreen(
        onSaved: () => _openTab(0),
      ),
      const ActivityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
