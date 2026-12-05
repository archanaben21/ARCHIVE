
import 'package:flutter/material.dart';

import 'memories_screen.dart';
import 'notes_screen.dart';
import 'places_screen.dart';
import 'interests_screen.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);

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
        page = const PlacesScreen();
        break;

      case 'Interests':
        page = const CollectionDetailPage(
          title: 'Interests',
          child: InterestsScreen(),
        );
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
      return const PlacesScreen();
    }

    if (title == 'Interests') {
      return const CollectionDetailPage(
        title: 'Interests',
        child: InterestsScreen(),
      );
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
