import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SharePopup {
  static void showShareWithPopup(BuildContext context, String shareLink) {
    final height = MediaQuery.of(context).size.height;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta != null && details.primaryDelta! > 10) {
              Navigator.of(context).pop();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            height: height * 0.32,
            margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 150,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    "Share with",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ShareIconButton(
                      icon: Icons.facebook,
                      label: "Facebook",
                      onTap: () {
                        Navigator.of(context).pop();
                        TopNotification.show(context, "Shared", "Shared to Facebook");
                      },
                    ),
                    _ShareIconButton(
                      icon: Icons.send,
                      label: "Telegram",
                      onTap: () {
                        Navigator.of(context).pop();
                        TopNotification.show(context, "Shared", "Shared to Telegram");
                      },
                    ),
                    _ShareIconButton(
                      icon: Icons.chat,
                      label: "WhatsApp",
                      onTap: () {
                        Navigator.of(context).pop();
                        TopNotification.show(context, "Shared", "Shared to WhatsApp");
                      },
                    ),
                    _ShareIconButton(
                      icon: Icons.link,
                      label: "Copy",
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: shareLink));
                        Navigator.of(context).pop();
                        TopNotification.show(context, "Copied", "Link copied");
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          shareLink,
                          style: const TextStyle(fontSize: 14, color: Color.fromARGB(221, 131, 131, 131)),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: shareLink));
                          Navigator.of(context).pop();
                          TopNotification.show(context, "Copied", "Link copied");
                        },
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShareIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: Colors.black),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
        ],
      ),
    );
  }
}

class TopNotification extends StatefulWidget {
  final String title;
  final String subtitle;

  const TopNotification({super.key, required this.title, required this.subtitle});

  static void show(BuildContext context, String title, String subtitle) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (context) => TopNotification(title: title, subtitle: subtitle),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 3500), () {
      entry.remove();
    });
  }

  @override
  State<TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<TopNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _offset = Tween<Offset>(begin: const Offset(0, -1), end: const Offset(0, 0))
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final popupWidth = screenWidth * 0.96; // 95% màn hình
    final height = MediaQuery.of(context).size.height * 0.1; // cao khoảng 10% màn hình

    return Positioned(
      top: 0,
      left: (screenWidth - popupWidth) / 2, // căn giữa
      child: SlideTransition(
        position: _offset,
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: Container(
                width: popupWidth,
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), // chỉnh màu background
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: const TextStyle(
                            color: Color.fromARGB(255, 226, 226, 226),
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(widget.subtitle,
                        style: const TextStyle(color: Color.fromARGB(255, 192, 192, 192), fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
