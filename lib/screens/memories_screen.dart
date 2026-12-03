
import 'package:flutter/material.dart';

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

  final List<Map<String, String>> _memories = [];

  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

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
            onPressed: () {
              showDialog(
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
                                        final pickedDate =
                                            await showDatePicker(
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
                                        style: const TextStyle(
                                          color: charcoal,
                                        ),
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
                            onPressed: () {
                              final title =
                                  _titleController.text.trim();

                              final description =
                                  _descriptionController.text.trim();

                              if (title.isEmpty) {
                                return;
                              }

                              setState(() {
                                _memories.add({
                                  'title': title,
                                  'description': description,
                                  'date': formatDate(_selectedDate),
                                });
                              });

                              _titleController.clear();
                              _descriptionController.clear();
                              _selectedDate = DateTime.now();

                              Navigator.pop(dialogContext);
                            },
                            child: const Text('Save memory'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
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
            child: _memories.isEmpty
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
                        margin: const EdgeInsets.only(bottom: 16),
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      memory['title']!,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color: charcoal,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _memories.removeAt(index);
                                      });
                                    },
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
                                memory['description']!.isEmpty
                                    ? 'A moment worth remembering.'
                                    : memory['description']!,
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
                                    memory['date']!,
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
