import 'package:flutter/material.dart';

import '../screens/history_screen.dart';
import '../screens/home_screen.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            context: context,
            icon: Icons.home_outlined,
            isSelected: currentIndex == 0,
            screen: const HomeScreen(),
          ),

          _navItem(
            context: context,
            icon: Icons.bar_chart,
            isSelected: currentIndex == 1,

            // Analytics screen পরে বানাবো
            screen: const HomeScreen(),
          ),

          _navItem(
            context: context,
            icon: Icons.swap_vert,
            isSelected: currentIndex == 2,
            screen: const HistoryScreen(),
          ),

          _navItem(
            context: context,
            icon: Icons.grid_view_rounded,
            isSelected: currentIndex == 3,

            // More/Menu পরে বানাবো
            screen: const HomeScreen(),
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required BuildContext context,
    required IconData icon,
    required bool isSelected,
    required Widget screen,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isSelected ? Colors.white : Colors.black),
      ),
    );
  }
}
