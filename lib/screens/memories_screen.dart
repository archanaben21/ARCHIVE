
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import '../database/archive_database.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  final TextEditingController _titleController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  late final ArchiveDatabase _database;

  List<Memory> _memories = [];

  bool _isLoading = true;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _database = ArchiveDatabase();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final memories = await _database.getAllMemories();

    if (!mounted) return;

    setState(() {
      _memories = memories;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _database.close();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // ADD MEMORY

  Future<void> _saveMemory(BuildContext dialogContext) async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) return;

    await _database.insertMemory(
      MemoriesCompanion.insert(
        title: title,
        description: description,
        date: _selectedDate,
      ),
    );

    await _loadMemories();

    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();

    if (!dialogContext.mounted) return;

    Navigator.pop(dialogContext);
  }

  // EDIT MEMORY

  Future<void> _editMemory(
    BuildContext dialogContext,
    Memory memory,
  ) async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) return;

    await _database.updateMemory(
      memory.id,
      MemoriesCompanion(
        title: Value(title),
        description: Value(description),
        date: Value(_selectedDate),
      ),
    );

    await _loadMemories();

    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();

    if (!dialogContext.mounted) return;

    Navigator.pop(dialogContext);
  }

  // DELETE MEMORY

  Future<void> _deleteMemory(int id) async {
    await _database.deleteMemory(id);
    await _loadMemories();
  }

  // ADD MEMORY DIALOG

  Future<void> _showAddMemoryDialog() async {
    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Create a memory'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Memory title',
                        hintText: 'Give this moment a name',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Write about this moment...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          color: accent,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextButton(
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: dialogContext,
                                initialDate: _selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );

                              if (pickedDate != null) {
                                updateDialog(() {
                                  _selectedDate = pickedDate;
                                });
                              }
                            },
                            child: Text(
                              'Select date: ${formatDate(_selectedDate)}',
                              style: const TextStyle(color: charcoal),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => _saveMemory(dialogContext),
                  child: const Text('Save memory'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // EDIT MEMORY DIALOG

  Future<void> _showEditMemoryDialog(Memory memory) async {
    _titleController.text = memory.title;
    _descriptionController.text = memory.description;
    _selectedDate = memory.date;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Edit memory'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Memory title',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          color: accent,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextButton(
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: dialogContext,
                                initialDate: _selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );

                              if (pickedDate != null) {
                                updateDialog(() {
                                  _selectedDate = pickedDate;
                                });
                              }
                            },
                            child: Text(
                              'Select date: ${formatDate(_selectedDate)}',
                              style: const TextStyle(color: charcoal),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => _editMemory(dialogContext, memory),
                  child: const Text('Update memory'),
                ),
              ],
            );
          },
        );
      },
    );

    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();
  }

  // MAIN UI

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
          const SizedBox(height: 30),
          const Text(
            'Your memories live here.',
            style: TextStyle(
              fontSize: 20,
              color: charcoal,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'A little space for your favourite moments.',
            style: TextStyle(
              fontSize: 13,
              color: muted,
            ),
          ),
          const SizedBox(height: 30),

          ElevatedButton.icon(
            onPressed: _showAddMemoryDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add a memory'),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          const SizedBox(height: 30),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: accent,
                    ),
                  )
                : _memories.isEmpty
                    ? const Center(
                        child: Text(
                          'Your memories will appear here.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _memories.length,
                        itemBuilder: (context, index) {
                          final memory = _memories[index];

                          return Card(
                            color: const Color(0xFFECE6DB),
                            elevation: 0,
                            margin: const EdgeInsets.only(
                              bottom: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          memory.title,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: charcoal,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _showEditMemoryDialog(memory),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          color: accent,
                                        ),
                                        tooltip: 'Edit memory',
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _deleteMemory(memory.id),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: muted,
                                        ),
                                        tooltip: 'Delete memory',
                                      ),
                                    ],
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
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 14,
                                        color: muted,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        formatDate(memory.date),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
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
