import 'package:flutter/material.dart';
import '../widgets/app_bottom_nav.dart';
import 'dashboard_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_hotels_screen.dart';
import 'trip_planner_form_screen.dart';

/// MainShell
///
/// ✅ تعديل جديد: أضفنا تاب سادس "Dashboard" بعد Profile. الفكرة
/// الأساسية لسه زي ما هي — IndexedStack واحد، تبديل anyIndex بس من
/// غير push/pop، وكل تاب بيحافظ على حالته.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // الشاشات بترتيب التابات في AppBottomNav بالظبط:
  // 0: Home, 1: Search, 2: AI Planner, 3: Favorites, 4: Profile, 5: Dashboard
  static const List<Widget> _tabs = [
    HomeScreen(),
    SearchHotelsScreen(),
    TripPlannerFormScreen(),
    FavoritesScreen(),
    ProfileScreen(),
    DashboardScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}