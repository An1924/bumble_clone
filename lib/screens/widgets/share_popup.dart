import 'package:flutter/material.dart';

class SharePopup extends StatelessWidget {
  const SharePopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: const Center(
        child: Text("Share Popup"),
      ),
    );
  }
}
