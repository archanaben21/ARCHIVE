
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/archive_database.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({
    super.key,
    this.initialMemoryId,
  });

  final int? initialMemoryId;

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);
  static const cardColor = Color(0xFFECE6DB);
  static const backgroundColor = Color(0xFFF7F4EE);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();

  late final ArchiveDatabase _database;

  List<Memory> _memories = [];
  List<Place> _places = [];

  final Map<int, List<MemoryPhoto>> _photos = {};

  bool _isLoading = true;
  bool _isPickingPhotos = false;

  DateTime _selectedDate = DateTime.now();
  int? _selectedPlaceId;

  @override
  void initState() {
    super.initState();
    _database = ArchiveDatabase();
    _loadMemories();
  }

  // LOAD MEMORIES, PLACES AND PHOTOS

  Future<void> _loadMemories() async {
    final memories = await _database.getAllMemories();
    final places = await _database.getAllPlaces();

    final Map<int, List<MemoryPhoto>> loadedPhotos = {};

    for (final memory in memories) {
      loadedPhotos[memory.id] =
          await _database.getPhotosForMemory(memory.id);
    }

    if (!mounted) return;

    setState(() {
      _memories = memories;
      _places = places;
      _photos
        ..clear()
        ..addAll(loadedPhotos);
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

  String? _getPlaceName(int? placeId) {
    if (placeId == null) return null;

    for (final place in _places) {
      if (place.id == placeId) return place.name;
    }

    return null;
  }

  // PLACE SELECTOR

  Widget _buildPlaceSelector(
    void Function(void Function()) updateDialog,
  ) {
    final validPlaceIds = _places.map((place) => place.id).toSet();

    if (_selectedPlaceId != null &&
        !validPlaceIds.contains(_selectedPlaceId)) {
      _selectedPlaceId = null;
    }

    return DropdownButtonFormField<int?>(
      initialValue: _selectedPlaceId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Associated place',
        prefixIcon: Icon(
          Icons.place_outlined,
          color: accent,
        ),
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('No place selected'),
        ),
        ..._places.map(
          (place) => DropdownMenuItem<int?>(
            value: place.id,
            child: Text(
              place.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: (value) {
        updateDialog(() {
          _selectedPlaceId = value;
        });
      },
    );
  }

  // PHOTO STORAGE DIRECTORY

  Future<Directory> _getPhotosDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      p.join(appDirectory.path, 'ARCHIVE', 'photos'),
    );

    if (!await photosDirectory.exists()) {
      await photosDirectory.create(recursive: true);
    }

    return photosDirectory;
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
        placeId: Value(_selectedPlaceId),
      ),
    );

    await _loadMemories();

    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();
    _selectedPlaceId = null;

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
        placeId: Value(_selectedPlaceId),
      ),
    );

    await _loadMemories();

    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();
    _selectedPlaceId = null;

    if (!dialogContext.mounted) return;

    Navigator.pop(dialogContext);
  }

  // ADD MEMORY DIALOG

  Future<void> _showAddMemoryDialog() async {
    _titleController.clear();
    _descriptionController.clear();
    _selectedDate = DateTime.now();
    _selectedPlaceId = null;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Create a memory'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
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
                      _buildPlaceSelector(updateDialog),
                      const SizedBox(height: 16),
                      TextButton(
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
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
    _selectedPlaceId = memory.placeId;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Edit memory'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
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
                      _buildPlaceSelector(updateDialog),
                      const SizedBox(height: 16),
                      TextButton(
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      _editMemory(dialogContext, memory),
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
    _selectedPlaceId = null;
  }

  // DELETE MEMORY AND ITS PHOTO FILES

  Future<void> _deleteMemory(int id) async {
    final photos = _photos[id] ?? [];

    for (final photo in photos) {
      final file = File(photo.filePath);

      if (await file.exists()) {
        await file.delete();
      }
    }

    await _database.deleteMemory(id);
    await _loadMemories();
  }

  // PICK AND SAVE PHOTOS

  Future<void> _pickAndAttachPhotos(int memoryId) async {
    if (_isPickingPhotos) return;

    setState(() {
      _isPickingPhotos = true;
    });

    try {
      final selectedFiles =
          await FilePicker.pickFiles(type: FileType.image);

      if (selectedFiles.isEmpty) return;

      final photosDirectory = await _getPhotosDirectory();

      final existingCover =
          await _database.getCoverPhotoForMemory(memoryId);

      bool shouldSetCover = existingCover == null;

      for (final selectedFile in selectedFiles) {
        final extension = p.extension(selectedFile.name).isEmpty
            ? '.jpg'
            : p.extension(selectedFile.name);

        final fileName =
            '${DateTime.now().microsecondsSinceEpoch}_${selectedFile.name.hashCode}$extension';

        final destinationPath =
            p.join(photosDirectory.path, fileName);

        final destinationFile = File(destinationPath);
        final sourcePath = selectedFile.path;

        if (sourcePath != null &&
            await File(sourcePath).exists()) {
          await File(sourcePath).copy(destinationPath);
        } else {
          final bytes = await selectedFile.readAsBytes();
          await destinationFile.writeAsBytes(bytes);
        }

        await _database.insertPhoto(
          memoryId: memoryId,
          filePath: destinationPath,
          isCover: shouldSetCover,
        );

        shouldSetCover = false;
      }

      await _loadMemories();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${selectedFiles.length} photo(s) added to your memory.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add photos: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingPhotos = false;
        });
      }
    }
  }

  // SET MEMORY COVER PHOTO

  Future<void> _setMemoryCoverPhoto(MemoryPhoto photo) async {
    final success = await _database.setMemoryCoverPhoto(
      memoryId: photo.memoryId,
      photoId: photo.id,
    );

    if (!success || !mounted) return;

    await _loadMemories();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Memory cover photo updated.'),
      ),
    );
  }

  // DELETE INDIVIDUAL PHOTO

  Future<void> _deletePhoto(MemoryPhoto photo) async {
    final file = File(photo.filePath);

    if (await file.exists()) {
      await file.delete();
    }

    await _database.deletePhotoRecord(photo.id);

    if (photo.isCover) {
      final remainingPhotos =
          await _database.getPhotosForMemory(photo.memoryId);

      if (remainingPhotos.isNotEmpty) {
        await _database.setMemoryCoverPhoto(
          memoryId: photo.memoryId,
          photoId: remainingPhotos.first.id,
        );
      }
    }

    await _loadMemories();
  }

  // FULL-SIZE PHOTO PREVIEW

  Future<void> _showPhotoPreview(
    Memory memory,
    MemoryPhoto photo,
  ) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          title: Text(
            memory.title,
            style: const TextStyle(
              color: charcoal,
              fontWeight: FontWeight.w400,
            ),
          ),
          content: SizedBox(
            width: MediaQuery.of(dialogContext).size.width * 0.7,
            height: MediaQuery.of(dialogContext).size.height * 0.55,
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: Image.file(
                File(photo.filePath),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 60,
                      color: muted,
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _deletePhoto(photo);
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete photo'),
              style: TextButton.styleFrom(
                foregroundColor: muted,
              ),
            ),
            if (!photo.isCover)
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await _setMemoryCoverPhoto(photo);
                },
                icon: const Icon(Icons.star_outline),
                label: const Text('Set as cover'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Current cover photo',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // PHOTO GALLERY

  Widget _buildPhotoGallery(Memory memory) {
    final photos = _photos[memory.id] ?? [];

    if (photos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: photos.map((photo) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  GestureDetector(
                    onTap: () => _showPhotoPreview(memory, photo),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(photo.filePath),
                        width: 145,
                        height: 115,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 145,
                            height: 115,
                            color: Colors.white54,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: muted,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (photo.isCover)
                    Positioned(
                      left: 5,
                      top: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'COVER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _deletePhoto(photo),
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            Icons.close,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!photo.isCover)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Material(
                        color: Colors.black54,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _setMemoryCoverPhoto(photo),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.star_outline,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                photo.isCover ? 'Cover photo' : 'Tap to view',
                style: TextStyle(
                  fontSize: 11,
                  color: photo.isCover ? accent : muted,
                  fontWeight:
                      photo.isCover ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // FULL-SCREEN MEMORY VIEW WHEN OPENED FROM SEARCH

  Widget _buildSearchMemoryDetail(Memory memory) {
    final placeName = _getPlaceName(memory.placeId);
    final photoCount = (_photos[memory.id] ?? []).length;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: charcoal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Search',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Memory',
          style: TextStyle(
            fontFamily: 'Georgia',
            color: charcoal,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memory.title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 30,
                    color: charcoal,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  memory.description.isEmpty
                      ? 'A moment worth remembering.'
                      : memory.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.8,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'DATE: ${formatDate(memory.date)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                    letterSpacing: 0.8,
                  ),
                ),
                if (placeName != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'PLACE: $placeName',
                    style: const TextStyle(
                      fontSize: 11,
                      color: muted,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
                const SizedBox(height: 30),
                Text(
                  'PHOTOS ($photoCount)',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.5,
                    color: accent,
                  ),
                ),
                _buildPhotoGallery(memory),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _isPickingPhotos
                      ? null
                      : () => _pickAndAttachPhotos(memory.id),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add photos'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    side: const BorderSide(color: accent),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showEditMemoryDialog(memory),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit memory'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // MEMORY CARD

  Widget _buildMemoryCard(Memory memory) {
    final photoCount = (_photos[memory.id] ?? []).length;
    final placeName = _getPlaceName(memory.placeId);

    return Card(
      color: cardColor,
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
                    memory.title,
                    style: const TextStyle(
                      fontSize: 18,
                      color: charcoal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _showEditMemoryDialog(memory),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: accent,
                  ),
                  tooltip: 'Edit memory',
                ),
                IconButton(
                  onPressed: () => _deleteMemory(memory.id),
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
            if (placeName != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    placeName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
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
                const SizedBox(width: 18),
                const Icon(
                  Icons.photo_library_outlined,
                  size: 15,
                  color: muted,
                ),
                const SizedBox(width: 5),
                Text(
                  '$photoCount photos',
                  style: const TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
              ],
            ),
            _buildPhotoGallery(memory),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isPickingPhotos
                  ? null
                  : () => _pickAndAttachPhotos(memory.id),
              icon: const Icon(
                Icons.add_photo_alternate_outlined,
                size: 18,
              ),
              label: const Text('Add photos'),
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: const BorderSide(color: accent),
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
    if (widget.initialMemoryId != null) {
      if (_isLoading) {
        return const Scaffold(
          backgroundColor: backgroundColor,
          body: Center(
            child: CircularProgressIndicator(color: accent),
          ),
        );
      }

      final selectedMemories = _memories.where(
        (memory) => memory.id == widget.initialMemoryId,
      );

      if (selectedMemories.isEmpty) {
        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: backgroundColor,
            foregroundColor: charcoal,
            title: const Text(
              'Memory not found',
              style: TextStyle(color: charcoal),
            ),
          ),
          body: const Center(
            child: Text(
              'This memory could not be found.',
              style: TextStyle(color: muted),
            ),
          ),
        );
      }

      return _buildSearchMemoryDetail(selectedMemories.first);
    }

    return Container(
      color: backgroundColor,
      child: Padding(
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
                            return _buildMemoryCard(
                              _memories[index],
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
