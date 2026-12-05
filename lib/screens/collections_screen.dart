
import 'package:flutter/material.dart';

import 'memories_screen.dart';
import 'notes_screen.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);
  static const accent = Color(0xFFAA9275);

  void _openSection(BuildContext context, String section) {
    debugPrint('ARCHIVE: Opening collection: $section');

    late Widget page;

    switch (section) {
      case 'Memories':
        page = const CollectionDetailPage(
          title: 'Memories',
          child: MemoriesScreen(),
        );
        break;

      case 'Notes':
        page = const CollectionDetailPage(
          title: 'Notes',
          child: NotesScreen(),
        );
        break;

      case 'Places':
        page = const PlacesCollectionPage();
        break;

      case 'Interests':
        page = const InterestsCollectionPage();
        break;

      default:
        debugPrint('ARCHIVE: Unknown collection: $section');
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collections = [
      ('01', 'Memories', 'Moments worth keeping',
          Icons.photo_library_outlined),
      ('02', 'Notes', 'Thoughts and ideas',
          Icons.edit_note_outlined),
      ('03', 'Places', 'Journeys and destinations',
          Icons.map_outlined),
      ('04', 'Interests', 'Everything that inspires you',
          Icons.bookmark_border),
    ];

    return Container(
      color: background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Collections',
              style: TextStyle(
                fontSize: 34,
                color: charcoal,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'A place for everything.',
              style: TextStyle(
                fontSize: 14,
                color: muted,
              ),
            ),
            const SizedBox(height: 35),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: collections.length,
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 290,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                mainAxisExtent: 155,
              ),
              itemBuilder: (context, index) {
                final item = collections[index];

                return Material(
                  color: card,
                  borderRadius: BorderRadius.circular(5),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      debugPrint(
                        'ARCHIVE: Card tapped: ${item.$2}',
                      );
                      _openSection(context, item.$2);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(item.$4, color: charcoal),
                              Text(
                                item.$1,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.$2,
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: charcoal,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.$3,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// COMMON NAVIGATION PAGE FOR MEMORIES AND NOTES

class CollectionDetailPage extends StatelessWidget {
  final String title;
  final Widget child;

  const CollectionDetailPage({
    super.key,
    required this.title,
    required this.child,
  });

  static const background = Color(0xFFF7F4EE);
  static const charcoal = Color(0xFF33332F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: charcoal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to Collections',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: charcoal,
            fontSize: 20,
          ),
        ),
      ),
      body: child,
    );
  }
}

// PLACES PAGE

class PlacesCollectionPage extends StatelessWidget {
  const PlacesCollectionPage({super.key});

  static const background = Color(0xFFF7F4EE);
  static const card = Color(0xFFECE6DB);
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: charcoal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to Collections',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Places',
          style: TextStyle(
            color: charcoal,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Your places',
                  style: TextStyle(
                    fontSize: 32,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'A personal map of the places that make up your life.',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: background,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.map_outlined,
                          size: 48,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Your world, collected.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          color: charcoal,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Save meaningful destinations, favourite '
                        'corners, places you have visited and '
                        'locations connected to your memories.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: accent),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'Your places will appear here',
                          style: TextStyle(
                            fontSize: 12,
                            color: charcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'What you can collect',
                  style: TextStyle(
                    fontSize: 19,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 16),
                const _PlaceFeature(
                  icon: Icons.location_on_outlined,
                  title: 'Meaningful locations',
                  description:
                      'Keep the places you want to remember.',
                ),
                const SizedBox(height: 12),
                const _PlaceFeature(
                  icon: Icons.photo_outlined,
                  title: 'Memories connected to places',
                  description:
                      'Bring your photos and experiences together.',
                ),
                const SizedBox(height: 12),
                const _PlaceFeature(
                  icon: Icons.public_outlined,
                  title: 'Your personal map',
                  description:
                      'Build a visual record of the places in your life.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PlaceFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  static const card = Color(0xFFECE6DB);
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, size: 25, color: accent),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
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

// INTERESTS PAGE

class InterestsCollectionPage extends StatelessWidget {
  const InterestsCollectionPage({super.key});

  static const background = Color(0xFFF7F4EE);
  static const card = Color(0xFFECE6DB);
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: charcoal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to Collections',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Interests',
          style: TextStyle(
            color: charcoal,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Things you love',
                  style: TextStyle(
                    fontSize: 32,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Collect the subjects, activities and ideas '
                  'that make you curious about the world.',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: background,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_border,
                          size: 46,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'A collection of what inspires you.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          color: charcoal,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Your interests will have a home here. '
                        'From favourite hobbies to new subjects '
                        'you want to explore.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: accent),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'Your interests will appear here',
                          style: TextStyle(
                            fontSize: 12,
                            color: charcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'What you can collect',
                  style: TextStyle(
                    fontSize: 19,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 16),
                const _InterestFeature(
                  icon: Icons.palette_outlined,
                  title: 'Hobbies and creativity',
                  description:
                      'Activities, crafts and creative pursuits.',
                ),
                const SizedBox(height: 12),
                const _InterestFeature(
                  icon: Icons.lightbulb_outline,
                  title: 'Topics and ideas',
                  description:
                      'Subjects you love learning about.',
                ),
                const SizedBox(height: 12),
                const _InterestFeature(
                  icon: Icons.auto_stories_outlined,
                  title: 'Books and discoveries',
                  description:
                      'Things you read, discover and want to revisit.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InterestFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _InterestFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  static const card = Color(0xFFECE6DB);
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, size: 25, color: accent),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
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

// COMPATIBILITY PAGE FOR HOME SCREEN NAVIGATION

class SimpleCollectionPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const SimpleCollectionPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (title == 'Places') {
      return const PlacesCollectionPage();
    }

    if (title == 'Interests') {
      return const InterestsCollectionPage();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F4EE),
        foregroundColor: const Color(0xFF33332F),
        elevation: 0,
        title: Text(title),
      ),
      body: Center(
        child: Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF858078),
          ),
        ),
      ),
    );
  }
}
