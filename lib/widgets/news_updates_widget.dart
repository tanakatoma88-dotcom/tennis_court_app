// lib/widgets/news_updates_widget.dart
import 'package:flutter/material.dart';

class NewsUpdatesWidget extends StatelessWidget {
  const NewsUpdatesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5), // Semi-transparent background
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      // FIX: Removed 'const' from the Column to allow runtime properties like withOpacity.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // This Text widget can still be const
          const Text(
            "Tournament News",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          // This SizedBox can also be const
          const SizedBox(height: 12),
          // This Text widget CANNOT be const because its style uses withOpacity().
          Text(
            "Day 3 Recap: We saw major upsets in the morning session as the 8th seed was knocked out in a thrilling three-set match. The evening sessions are expected to begin on schedule. Please check the 'Order of Play' for updated court assignments.",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9), // This is now valid.
              fontSize: 16,
              height: 1.4, // Line height for better readability
            ),
          ),
        ],
      ),
    );
  }
}
