
import 'package:flutter/material.dart';

import '../database/archive_database.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const background = Color(0xFFF7F4EE);
  static const accent = Color(0xFFAA9275);

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  late final ArchiveDatabase _database;

  List<Interest> _interests = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _database = ArchiveDatabase();
    _loadInterests();
  }

  // LOAD INTERESTS

  Future<void> _loadInterests() async {
    try {
      final interests = await _database.getAllInterests();

      if (!mounted) return;

      setState(() {
        _interests = interests;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load your interests: $error';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _database.close();
    super.dispose();
  }

  // FORMAT DATE

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // CREATE OR UPDATE INTEREST

  Future<void> _saveInterest(
    BuildContext dialogContext, {
    Interest? interest,
  }) async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        const SnackBar(
          content: Text('Please enter an interest name.'),
        ),
      );
      return;
    }

    try {
      if (interest == null) {
        await _database.insertInterest(
          name: name,
          description: description,
        );
      } else {
        await _database.updateInterest(
          interest.id,
          name: name,
          description: description,
        );
      }

      await _loadInterests();

      if (!dialogContext.mounted) return;

      Navigator.pop(dialogContext);

      _nameController.clear();
      _descriptionController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            interest == null
                ? 'Your interest has been saved.'
                : 'Your interest has been updated.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your interest: $error'),
        ),
      );
    }
  }

  // DELETE INTEREST

  Future<void> _deleteInterest(Interest interest) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          title: const Text(
            'Delete interest?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: charcoal,
            ),
          ),
          content: const Text(
            'This interest will be permanently deleted.',
            style: TextStyle(
              fontSize: 14,
              color: muted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.redAccent,
              ),
              child: const Text(
                'Delete',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    try {
      await _database.deleteInterest(interest.id);
      await _loadInterests();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest deleted.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete interest: $error'),
        ),
      );
    }
  }

  // CREATE INTEREST DIALOG

  Future<void> _showCreateInterestDialog() async {
    _nameController.clear();
    _descriptionController.clear();

    await _showInterestDialog();
  }

  // EDIT INTEREST DIALOG

  Future<void> _showEditInterestDialog(
    Interest interest,
  ) async {
    _nameController.text = interest.name;
    _descriptionController.text = interest.description;

    await _showInterestDialog(interest: interest);
  }

  // INTEREST EDITOR

  Future<void> _showInterestDialog({
    Interest? interest,
  }) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          title: Text(
            interest == null ? 'Add an interest' : 'Edit interest',
            style: const TextStyle(
              color: charcoal,
              fontSize: 21,
              fontWeight: FontWeight.w400,
              fontFamily: 'Georgia',
            ),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    autofocus: true,
                    maxLength: 100,
                    decoration: InputDecoration(
                      labelText: 'Interest name',
                      hintText: 'e.g. Photography, Neuroscience...',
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
                    controller: _descriptionController,
                    minLines: 3,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      hintText:
                          'Why does this interest you? What would '
                          'you like to explore?',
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
                style: TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => _saveInterest(
                dialogContext,
                interest: interest,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                ),
              ),
              child: Text(
                interest == null ? 'Save interest' : 'Update interest',
              ),
            ),
          ],
        );
      },
    );

    _nameController.clear();
    _descriptionController.clear();
  }

  // INTEREST CARD

  Widget _buildInterestCard(Interest interest) {
    return Card(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.favorite_border,
                  color: accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    interest.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Georgia',
                      color: charcoal,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      _showEditInterestDialog(interest),
                  tooltip: 'Edit interest',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: accent,
                    size: 19,
                  ),
                ),
                IconButton(
                  onPressed: () => _deleteInterest(interest),
                  tooltip: 'Delete interest',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: muted,
                    size: 19,
                  ),
                ),
              ],
            ),
            if (interest.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                interest.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  fontWeight: FontWeight.w400,
                  color: muted,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFD8CEBF)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Added ${_formatDate(interest.createdAt)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: muted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_calendar_outlined,
                      size: 13,
                      color: muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Updated ${_formatDate(interest.updatedAt)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: muted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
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
              Icons.favorite_border,
              size: 44,
              color: accent,
            ),
            SizedBox(height: 18),
            Text(
              'A collection of what inspires you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w400,
                color: charcoal,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Save the subjects, activities and ideas '
              'that make you curious about the world.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.7,
                fontWeight: FontWeight.w400,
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
              'A home for the things that inspire you.',
              style: TextStyle(
                fontSize: 14,
                color: muted,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'What you love exploring.',
                    style: TextStyle(
                      fontSize: 19,
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w400,
                      color: charcoal,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showCreateInterestDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add an interest'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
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
                      : _interests.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              itemCount: _interests.length,
                              itemBuilder: (context, index) {
                                return _buildInterestCard(
                                  _interests[index],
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
