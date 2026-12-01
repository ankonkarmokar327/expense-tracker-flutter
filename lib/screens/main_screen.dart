import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'history_screen.dart';
import 'analytics_screen.dart';
import 'more_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final GlobalKey<HomeScreenState> homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<AnalyticsScreenState> analyticsKey =
      GlobalKey<AnalyticsScreenState>();
  final GlobalKey<HistoryScreenState> historyKey =
      GlobalKey<HistoryScreenState>();

  late final List<Widget> screens = [
    HomeScreen(key: homeKey),
    AnalyticsScreen(key: analyticsKey),
    HistoryScreen(key: historyKey),
    const MoreScreen(),
  ];

  Widget navItem(IconData icon, int index) {
    bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });

        // Tab e gele oi screen er data refresh hobe
        if (index == 0) {
          homeKey.currentState?.loadTransactions();
        } else if (index == 1) {
          analyticsKey.currentState?.loadAnalytics();
        } else if (index == 2) {
          historyKey.currentState?.loadTransactions();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isSelected ? Colors.white : Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home_outlined, 0),
            navItem(Icons.bar_chart, 1),
            navItem(Icons.history, 2),
            navItem(Icons.grid_view_rounded, 3),
          ],
        ),
      ),
    );
  }
}
