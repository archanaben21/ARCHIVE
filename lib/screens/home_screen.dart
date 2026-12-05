
import 'package:flutter/material.dart';

import '../database/archive_database.dart';
import 'collections_screen.dart';
import 'memories_screen.dart';
import 'notes_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const HomeScreen({
    super.key,
    this.onNavigate,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);
  static const cream = Color(0xFFF7F4EE);
  static const cardColour = Color(0xFFECE6DB);

  late final ArchiveDatabase _database;

  List<Memory> _memories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _database = ArchiveDatabase();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final memories = await _database.getAllMemories();

      memories.sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;

      setState(() {
        _memories = memories;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('ARCHIVE: Error loading memories: $error');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _navigate(int index) {
    widget.onNavigate?.call(index);
  }

  // OPEN MEMORIES AND NOTES WITH BACK NAVIGATION

  void _openDetailPage(String title) {
    debugPrint('ARCHIVE: Opening $title from Home');

    late Widget page;

    switch (title) {
      case 'Memories':
        page = const MemoriesScreen();
        break;

      case 'Notes':
        page = const NotesScreen();
        break;

      default:
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CollectionDetailPage(
          title: title,
          child: page,
        ),
      ),
    );
  }

  // OPEN PLACES AND INTERESTS

  void _openCollectionPage(String title) {
    debugPrint('ARCHIVE: Opening $title from Home');

    late Widget page;

    switch (title) {
      case 'Places':
        page = const SimpleCollectionPage(
          title: 'Places',
          subtitle: 'Journeys and destinations',
          icon: Icons.map_outlined,
        );
        break;

      case 'Interests':
        page = const SimpleCollectionPage(
          title: 'Interests',
          subtitle: 'Everything that inspires you',
          icon: Icons.bookmark_border,
        );
        break;

      default:
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recentMemories = _memories.take(3).toList();

    return Container(
      color: cream,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ARCHIVE',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: charcoal,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'A PERSONAL COLLECTION OF LIFE',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 2,
                        color: muted,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: _loadMemories,
                  tooltip: 'Refresh dashboard',
                  icon: const Icon(
                    Icons.refresh,
                    color: charcoal,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 55),

            // WELCOME

            const Text(
              'YOUR SPACE. YOUR STORIES.',
              style: TextStyle(
                color: accent,
                fontSize: 11,
                letterSpacing: 2.5,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'A life worth\nremembering.',
              style: TextStyle(
                fontSize: 46,
                height: 1.15,
                color: charcoal,
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'A quiet place for everything you want to keep.',
              style: TextStyle(
                fontSize: 14,
                color: muted,
              ),
            ),

            const SizedBox(height: 35),

            // MEMORY COUNT

            Container(
              width: 260,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColour,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_stories_outlined,
                    color: accent,
                    size: 28,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your memories',
                    style: TextStyle(
                      color: muted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _isLoading
                      ? const CircularProgressIndicator(
                          color: accent,
                        )
                      : Text(
                          '${_memories.length}',
                          style: const TextStyle(
                            color: charcoal,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  const SizedBox(height: 4),
                  const Text(
                    'Moments collected so far',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            // QUICK ACTIONS

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => _navigate(1),
                  icon: const Icon(Icons.add),
                  label: const Text('Add to Archive'),
                  style: FilledButton.styleFrom(
                    backgroundColor: charcoal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 17,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _navigate(2),
                  icon: const Icon(Icons.search),
                  label: const Text('Explore'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: charcoal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 17,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),

            // COLLECTIONS

            _sectionTitle(
              'Your collections',
              'A place for everything',
            ),

            const SizedBox(height: 22),

            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 290,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                mainAxisExtent: 145,
              ),
              children: [
                _collectionCard(
                  '01',
                  'Memories',
                  'Moments worth keeping',
                  Icons.photo_library_outlined,
                  () => _openDetailPage('Memories'),
                ),
                _collectionCard(
                  '02',
                  'Notes',
                  'Thoughts and ideas',
                  Icons.edit_note_outlined,
                  () => _openDetailPage('Notes'),
                ),
                _collectionCard(
                  '03',
                  'Places',
                  'Journeys and destinations',
                  Icons.map_outlined,
                  () => _openCollectionPage('Places'),
                ),
                _collectionCard(
                  '04',
                  'Interests',
                  'Everything that inspires you',
                  Icons.bookmark_border,
                  () => _openCollectionPage('Interests'),
                ),
              ],
            ),

            const SizedBox(height: 50),

            // RECENT MEMORIES

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle(
                  'Recently added',
                  'Your latest memories',
                ),
                TextButton(
                  onPressed: () => _openDetailPage('Memories'),
                  child: const Text(
                    'View all',
                    style: TextStyle(color: accent),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: accent,
                ),
              )
            else if (recentMemories.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFE5DED2),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.auto_stories_outlined,
                      size: 35,
                      color: accent,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Your story starts here.',
                      style: TextStyle(
                        color: charcoal,
                        fontSize: 19,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'The things you save will find a home here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...recentMemories.map(
                (memory) => Card(
                  color: cardColour,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      memory.title,
                      style: const TextStyle(
                        color: charcoal,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            memory.description.isEmpty
                                ? 'A moment worth remembering.'
                                : memory.description,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatDate(memory.date),
                            style: const TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 15,
                      color: accent,
                    ),
                    onTap: () => _openDetailPage('Memories'),
                  ),
                ),
              ),

            const SizedBox(height: 40),

            const Center(
              child: Text(
                'ARCHIVE — Your life, kept close.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _collectionCard(
    String number,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColour,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: charcoal,
                  size: 23,
                ),
                Text(
                  number,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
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
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            color: charcoal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: muted,
          ),
        ),
      ],
    );
  }
}
