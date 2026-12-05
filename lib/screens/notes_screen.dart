
import 'package:flutter/material.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notes',
              style: TextStyle(
                fontSize: 34,
                color: charcoal,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'A home for your thoughts and ideas.',
              style: TextStyle(
                fontSize: 14,
                color: muted,
              ),
            ),
            const SizedBox(height: 35),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.edit_note_outlined,
                    size: 32,
                    color: charcoal,
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Your thoughts belong here.',
                    style: TextStyle(
                      fontSize: 21,
                      color: charcoal,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Capture ideas, reflections and little things '
                    'you never want to forget.',
                    style: TextStyle(
                      fontSize: 13,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Create a note'),
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: const BorderSide(color: accent),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
