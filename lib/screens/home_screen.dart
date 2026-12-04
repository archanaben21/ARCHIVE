
import 'package:flutter/material.dart';
import '../database/archive_database.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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

      memories.sort(
        (a, b) => b.date.compareTo(a.date),
      );

      if (!mounted) return;

      setState(() {
        _memories = memories;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to ARCHIVE',
            style: TextStyle(
              fontSize: 34,
              color: charcoal,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'A personal collection of life.',
            style: TextStyle(
              fontSize: 15,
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
              borderRadius: BorderRadius.circular(10),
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

          const SizedBox(height: 40),

          // RECENT MEMORIES

          Row(
            children: [
              const Text(
                'Recently remembered',
                style: TextStyle(
                  fontSize: 22,
                  color: charcoal,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _loadMemories,
                tooltip: 'Refresh memories',
                icon: const Icon(
                  Icons.refresh,
                  color: accent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: accent,
                    ),
                  )
                : recentMemories.isEmpty
                    ? const Center(
                        child: Text(
                          'Your story starts with your first memory.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: recentMemories.length,
                        itemBuilder: (context, index) {
                          final memory = recentMemories[index];

                          return Card(
                            color: cardColour,
                            elevation: 0,
                            margin: const EdgeInsets.only(
                              bottom: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    memory.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: charcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    memory.description.isEmpty
                                        ? 'A moment worth remembering.'
                                        : memory.description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: muted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _formatDate(memory.date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: muted,
                                    ),
                                  ),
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
  }
}
