import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            Icon(Icons.search, color: Colors.grey),
            Icon(Icons.feed, color: Colors.grey),
            Icon(Icons.auto_awesome, color: Colors.white, size: 32),
            Icon(Icons.chat_bubble_outline, color: Colors.grey),
            Icon(Icons.settings, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
