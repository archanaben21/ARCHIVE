
import 'package:flutter/material.dart';

import '../database/archive_database.dart';

class NotesScreen extends StatefulWidget {
  final int? initialNoteId;

  const NotesScreen({
    super.key,
    this.initialNoteId,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);
  static const accent = Color(0xFFAA9275);

  final TextEditingController _titleController =
      TextEditingController();

  final TextEditingController _contentController =
      TextEditingController();

  late final ArchiveDatabase _database;

  List<Note> _notes = [];

  bool _isLoading = true;
  bool _hasOpenedInitialNote = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _database = ArchiveDatabase();
    _loadNotes();
  }

  // LOAD NOTES

  Future<void> _loadNotes() async {
    try {
      final notes = await _database.getAllNotes();

      if (!mounted) return;

      setState(() {
        _notes = notes;
        _isLoading = false;
        _errorMessage = null;
      });

      if (widget.initialNoteId != null &&
          !_hasOpenedInitialNote) {
        final selectedNotes = notes.where(
          (note) => note.id == widget.initialNoteId,
        );

        if (selectedNotes.isNotEmpty) {
          _hasOpenedInitialNote = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showEditNoteDialog(selectedNotes.first);
            }
          });
        }
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load your notes: $error';
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _database.close();

    super.dispose();
  }

  // FORMAT DATE

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // CREATE OR UPDATE NOTE

  Future<void> _saveNote(
    BuildContext dialogContext, {
    Note? note,
  }) async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        const SnackBar(
          content: Text('Please enter a note title.'),
        ),
      );
      return;
    }

    try {
      if (note == null) {
        await _database.insertNote(
          title: title,
          content: content,
        );
      } else {
        await _database.updateNote(
          note.id,
          title: title,
          content: content,
        );
      }

      await _loadNotes();

      if (!dialogContext.mounted) return;

      Navigator.pop(dialogContext);

      _titleController.clear();
      _contentController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            note == null
                ? 'Your note has been saved.'
                : 'Your note has been updated.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your note: $error'),
        ),
      );
    }
  }

  // DELETE NOTE

  Future<void> _deleteNote(Note note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete note?'),
          content: const Text(
            'This note will be permanently deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.redAccent,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    try {
      await _database.deleteNote(note.id);
      await _loadNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note deleted.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete note: $error'),
        ),
      );
    }
  }

  // CREATE NOTE DIALOG

  Future<void> _showCreateNoteDialog() async {
    _titleController.clear();
    _contentController.clear();

    await _showNoteDialog();
  }

  // EDIT NOTE DIALOG

  Future<void> _showEditNoteDialog(Note note) async {
    _titleController.text = note.title;
    _contentController.text = note.content;

    await _showNoteDialog(note: note);
  }

  // NOTE EDITOR

  Future<void> _showNoteDialog({Note? note}) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          title: Text(
            note == null ? 'Create a note' : 'Edit note',
            style: const TextStyle(
              color: charcoal,
              fontSize: 22,
            ),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    autofocus: true,
                    maxLength: 100,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: 'Give your note a name',
                      filled: true,
                      fillColor: card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _contentController,
                    minLines: 5,
                    maxLines: 12,
                    decoration: InputDecoration(
                      labelText: 'Your thoughts',
                      hintText:
                          'Write something you want to remember...',
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              onPressed: () => _saveNote(
                dialogContext,
                note: note,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              child: Text(
                note == null ? 'Save note' : 'Update note',
              ),
            ),
          ],
        );
      },
    );

    _titleController.clear();
    _contentController.clear();
  }

  // NOTE CARD

  Widget _buildNoteCard(Note note) {
    return Card(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: charcoal,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _showEditNoteDialog(note),
                  tooltip: 'Edit note',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: accent,
                  ),
                ),
                IconButton(
                  onPressed: () => _deleteNote(note),
                  tooltip: 'Delete note',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              note.content.isEmpty
                  ? 'An empty page, ready for your thoughts.'
                  : note.content,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: muted,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFD8CEBF)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: muted,
                ),
                const SizedBox(width: 6),
                Text(
                  'Created ${_formatDate(note.createdAt)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.edit_calendar_outlined,
                  size: 13,
                  color: muted,
                ),
                const SizedBox(width: 6),
                Text(
                  'Edited ${_formatDate(note.updatedAt)}',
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

  // EMPTY STATE

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.edit_note_outlined,
              size: 48,
              color: charcoal,
            ),
            SizedBox(height: 18),
            Text(
              'Your thoughts belong here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                color: charcoal,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Capture ideas, reflections and little things '
              'you never want to forget.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MAIN UI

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
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Your personal notebook.',
                    style: TextStyle(
                      fontSize: 20,
                      color: charcoal,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showCreateNoteDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Create a note'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: accent,
                      ),
                    )
                  : _errorMessage != null
                      ? Center(
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: muted),
                          ),
                        )
                      : _notes.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              itemCount: _notes.length,
                              itemBuilder: (context, index) {
                                return _buildNoteCard(
                                  _notes[index],
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
