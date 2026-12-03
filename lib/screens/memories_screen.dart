import 'package:flutter/material.dart';

class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Memories',
            style: TextStyle(
              fontSize: 34,
              color: charcoal,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'The moments you want to remember.',
            style: TextStyle(
              fontSize: 14,
              color: muted,
            ),
          ),
          const SizedBox(height: 50),
          Center(
            child: Column(
              children: const [
                Icon(
                  Icons.photo_library_outlined,
                  size: 55,
                  color: accent,
                ),
                SizedBox(height: 20),
                Text(
                  'Your memories live here.',
                  style: TextStyle(
                    fontSize: 20,
                    color: charcoal,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Start collecting your favourite moments.',
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}