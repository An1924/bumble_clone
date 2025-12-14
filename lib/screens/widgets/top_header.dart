import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class TopHeader extends StatelessWidget {
  const TopHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Twinkle",
            style: TextStyle(
              fontSize: 30,
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Icon(Icons.tune, color: Colors.white, size: 28),
        ],
      ),
    );
  }
}
