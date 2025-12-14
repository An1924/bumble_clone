// lib/screens/hide_report_popup.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HideAndReportPopup {
  /// Step 1: show hide popup
  static void showHidePopup(
      BuildContext context, VoidCallback onHide, VoidCallback onHideAndReport) {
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
            padding: const EdgeInsets.all(16),
            height: height * 0.27,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 96, 96, 96), // Nền popup
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 28),
                    const Text(
                      "Hide this person",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 26), // cách lề trái/phải 16
                    child: const Text(
                      "When you hide someone, you won't see this person again and they won't see your profile - unless they've already seen your profile while swiping.",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                const Spacer(), // Giữ khoảng cách linh hoạt
                Row(
                  mainAxisAlignment: MainAxisAlignment.center, // Canh giữa hai nút
                  children: [
                    SizedBox(
                      width: 170, // Độ rộng nút nhỏ hơn
                      child: ElevatedButton(
                        onPressed: () {
                          onHide();
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Hide"),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 170, // Độ rộng nút nhỏ hơn
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onHideAndReport();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Hide and Report"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8), // Đẩy nút xuống thấp hơn một chút
              ],
            ),
          ),
        );
      },
    );
  }

  /// Step 2: show report popup
  static void showReportPopup(
      BuildContext context, Function(String reason) onReport) {
    final height = MediaQuery.of(context).size.height;
    final reasons = [
      {"label": "Fake profile", "icon": "✘︎"},
      {"label": "Inappropriate content", "icon": "⚠️"},
      {"label": "Scam or commercial", "icon": "🚩"},
      {"label": "Identify-based hate", "icon": "🚫"},
      {"label": "Off Twinkle behavior", "icon": "🔞"},
      {"label": "Undergrade", "icon": "🔊"},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: height * 0.5,
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 96, 96, 96), // Nền popup
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 28),
                  const Text(
                    "Report",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                "Don't worry, your feedback is anonymous and they won't know that you've blocked or reported them.",
                style: TextStyle(fontSize: 14, color: Color.fromARGB(221, 60, 60, 60)),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: reasons.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final reason = reasons[index];
                    return GestureDetector(
                      onTap: () {
                        onReport(reason["label"]!);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 90, 90, 90),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(reason["icon"]!,
                                style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 12),
                            Text(reason["label"]!,
                                style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
