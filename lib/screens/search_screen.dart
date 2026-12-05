
import 'package:flutter/material.dart';

import '../database/archive_database.dart';
import 'memories_screen.dart';
import 'notes_screen.dart';
import 'places_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);
  static const accent = Color(0xFFAA9275);

  final ArchiveDatabase _database = ArchiveDatabase();

  final TextEditingController _searchController =
      TextEditingController();

  List<Memory> _memories = [];
  List<Note> _notes = [];
  List<Place> _places = [];

  bool _isLoading = false;
  String _query = '';
  String? _errorMessage;

  int _searchRequest = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _database.close();
    super.dispose();
  }

  // --------------------------------------------------
  // SEARCH
  // --------------------------------------------------

  Future<void> _performSearch(String value) async {
    final query = value.trim();
    final request = ++_searchRequest;

    setState(() {
      _query = query;
      _errorMessage = null;
    });

    if (query.isEmpty) {
      setState(() {
        _memories = [];
        _notes = [];
        _places = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final results = await Future.wait([
        _database.searchMemories(query),
        _database.searchNotes(query),
        _database.searchPlaces(query),
      ]);

      if (!mounted || request != _searchRequest) return;

      setState(() {
        _memories = results[0] as List<Memory>;
        _notes = results[1] as List<Note>;
        _places = results[2] as List<Place>;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _searchRequest) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Something went wrong while searching.';
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _performSearch('');
  }

  // --------------------------------------------------
  // OPEN SAVED RECORDS
  // --------------------------------------------------

  Future<void> _openMemory(Memory memory) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemoriesScreen(
          initialMemoryId: memory.id,
        ),
      ),
    );
  }

  Future<void> _openNote(Note note) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotesScreen(
          initialNoteId: note.id,
        ),
      ),
    );
  }

  Future<void> _openPlace(Place place) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlacesScreen(
          initialPlaceId: place.id,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // DATE FORMATTING
  // --------------------------------------------------

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // --------------------------------------------------
  // SEARCH RESULT CARD
  // --------------------------------------------------

  Widget _buildResultCard({
    required IconData icon,
    required String title,
    required String description,
    required String metadata,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: card,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    color: accent,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 15,
                          color: charcoal,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (description.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 7),
                      Text(
                        metadata,
                        style: const TextStyle(
                          fontSize: 10,
                          color: muted,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 13,
                  color: muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // RESULT SECTION
  // --------------------------------------------------

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 24,
        bottom: 13,
      ),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 2,
              color: muted,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 10,
                color: charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_memories.isNotEmpty) ...[
          _buildSectionTitle('Memories', _memories.length),
          ..._memories.map(
            (memory) => _buildResultCard(
              icon: Icons.photo_library_outlined,
              title: memory.title,
              description: memory.description,
              metadata: _formatDate(memory.date),
              onTap: () => _openMemory(memory),
            ),
          ),
        ],
        if (_notes.isNotEmpty) ...[
          _buildSectionTitle('Notes', _notes.length),
          ..._notes.map(
            (note) => _buildResultCard(
              icon: Icons.edit_note_outlined,
              title: note.title,
              description: note.content,
              metadata: 'Updated ${_formatDate(note.updatedAt)}',
              onTap: () => _openNote(note),
            ),
          ),
        ],
        if (_places.isNotEmpty) ...[
          _buildSectionTitle('Places', _places.length),
          ..._places.map(
            (place) => _buildResultCard(
              icon: Icons.place_outlined,
              title: place.name,
              description: place.description,
              metadata: place.address.isEmpty
                  ? 'Place'
                  : place.address,
              onTap: () => _openPlace(place),
            ),
          ),
        ],
      ],
    );
  }

  // --------------------------------------------------
  // EMPTY STATES
  // --------------------------------------------------

  Widget _buildInitialState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search,
              size: 48,
              color: accent.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 20),
            const Text(
              'Find something meaningful.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 19,
                color: charcoal,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Search through your memories, notes and places.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 43,
              color: accent,
            ),
            const SizedBox(height: 18),
            const Text(
              'No results found.',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 18,
                color: charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Nothing matched "$_query". Try another search.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.5,
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final totalResults =
        _memories.length + _notes.length + _places.length;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explore',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 29,
                      color: charcoal,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Search your personal collection.',
                    style: TextStyle(
                      fontSize: 13,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // SEARCH FIELD

                  TextField(
                    controller: _searchController,
                    onChanged: _performSearch,
                    style: const TextStyle(
                      fontSize: 14,
                      color: charcoal,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search memories, notes, places...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: accent,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: _clearSearch,
                              icon: const Icon(
                                Icons.close,
                                color: muted,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: card,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 17,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: accent,
                          width: 1,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // SEARCH RESULTS

                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: accent,
                              strokeWidth: 2,
                            ),
                          )
                        : _errorMessage != null
                            ? Center(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : _query.isEmpty
                                ? _buildInitialState()
                                : totalResults == 0
                                    ? _buildNoResults()
                                    : SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '$totalResults result${totalResults == 1 ? '' : 's'} found',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: muted,
                                              ),
                                            ),
                                            _buildResults(),
                                            const SizedBox(height: 25),
                                          ],
                                        ),
                                      ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
