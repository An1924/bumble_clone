// lib/controllers/swipe_actions.dart
import 'package:flutter/material.dart';

class SwipeActions {
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;

  SwipeActions({
    required this.onSwipeLeft,
    required this.onSwipeRight,
  });

  void swipeLeft() => onSwipeLeft();
  void swipeRight() => onSwipeRight();
}
