
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/archive_database.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({
    super.key,
    this.initialPlaceId,
  });

  final int? initialPlaceId;

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  static const background = Color(0xFFF7F4EE);
  static const card = Color(0xFFECE6DB);
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const accent = Color(0xFFAA9275);

  late final ArchiveDatabase _database;

  List<Place> _places = [];
  final Map<int, PlacePhoto?> _coverPhotos = {};

  bool _isLoading = true;
  bool _isPickingPhotos = false;
  bool _hasOpenedInitialPlace = false;

  @override
  void initState() {
    super.initState();
    _database = ArchiveDatabase();
    _loadPlaces();
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }

  Future<void> _loadPlaces() async {
    try {
      final places = await _database.getAllPlaces();
      final covers = <int, PlacePhoto?>{};

      for (final place in places) {
        covers[place.id] =
            await _database.getCoverPhotoForPlace(place.id);
      }

      if (!mounted) return;

      setState(() {
        _places = places;
        _coverPhotos
          ..clear()
          ..addAll(covers);
        _isLoading = false;
      });

      if (widget.initialPlaceId != null &&
          !_hasOpenedInitialPlace) {
        final selectedPlaces = places
            .where((place) => place.id == widget.initialPlaceId)
            .toList();

        if (selectedPlaces.isNotEmpty) {
          _hasOpenedInitialPlace = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showPlaceDetails(selectedPlaces.first);
            }
          });
        }
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load places: $error'),
        ),
      );
    }
  }

  Future<void> _addPhotos(Place place) async {
    if (_isPickingPhotos) return;

    setState(() {
      _isPickingPhotos = true;
    });

    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.image,
      );

      if (pickedFiles.isEmpty) return;

      final appDirectory =
          await getApplicationDocumentsDirectory();

      final photoDirectory = Directory(
        p.join(
          appDirectory.path,
          'place_photos',
          place.id.toString(),
        ),
      );

      await photoDirectory.create(recursive: true);

      final existingCover =
          await _database.getCoverPhotoForPlace(place.id);

      bool hasCover = existingCover != null;
      int addedCount = 0;

      for (final pickedFile in pickedFiles) {
        final sourcePath = pickedFile.path;

        if (sourcePath == null) continue;

        final sourceFile = File(sourcePath);

        if (!await sourceFile.exists()) continue;

        final extension = p.extension(sourcePath);

        final fileName =
            'photo_${DateTime.now().microsecondsSinceEpoch}'
            '${addedCount}_$extension';

        final destinationPath = p.join(
          photoDirectory.path,
          fileName,
        );

        await sourceFile.copy(destinationPath);

        await _database.insertPlacePhoto(
          placeId: place.id,
          filePath: destinationPath,
          isCover: !hasCover,
        );

        hasCover = true;
        addedCount++;
      }

      await _loadPlaces();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            addedCount == 0
                ? 'No photos were added.'
                : '$addedCount '
                    '${addedCount == 1 ? 'photo' : 'photos'} added.',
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

  Future<void> _deletePlacePhoto(
    Place place,
    PlacePhoto photo,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: background,
        title: const Text(
          'Delete this photo?',
          style: TextStyle(color: charcoal),
        ),
        content: const Text(
          'This photo will be removed from this place.',
          style: TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final wasCover = photo.isCover;
      final file = File(photo.filePath);

      if (await file.exists()) {
        await file.delete();
      }

      await _database.deletePlacePhotoRecord(photo.id);

      if (wasCover) {
        final remaining =
            await _database.getPhotosForPlace(place.id);

        if (remaining.isNotEmpty) {
          await _database.setCoverPhoto(
            placeId: place.id,
            photoId: remaining.first.id,
          );
        }
      }

      await _loadPlaces();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo deleted.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete photo: $error'),
        ),
      );
    }
  }

  Future<void> _setCoverPhoto(
    Place place,
    PlacePhoto photo,
  ) async {
    try {
      await _database.setCoverPhoto(
        placeId: place.id,
        photoId: photo.id,
      );

      await _loadPlaces();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cover photo updated.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update cover photo: $error'),
        ),
      );
    }
  }

  Future<void> _showPlaceForm({Place? place}) async {
    final isEditing = place != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(
      text: place?.name ?? '',
    );

    final descriptionController = TextEditingController(
      text: place?.description ?? '',
    );

    final addressController = TextEditingController(
      text: place?.address ?? '',
    );

    final latitudeController = TextEditingController(
      text: place?.latitude?.toString() ?? '',
    );

    final longitudeController = TextEditingController(
      text: place?.longitude?.toString() ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          title: Text(
            isEditing ? 'Edit place' : 'Add a place',
            style: const TextStyle(
              color: charcoal,
              fontSize: 22,
            ),
          ),
          content: SizedBox(
            width: 430,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _formField(
                      controller: nameController,
                      label: 'Place name',
                      hint: 'e.g. A favourite café',
                      required: true,
                    ),
                    const SizedBox(height: 15),
                    _formField(
                      controller: descriptionController,
                      label: 'Description',
                      hint: 'Why is this place meaningful?',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 15),
                    _formField(
                      controller: addressController,
                      label: 'Address',
                      hint: 'Street, city or destination',
                    ),
                    const SizedBox(height: 15),
                    _formField(
                      controller: latitudeController,
                      label: 'Latitude (optional)',
                      hint: 'e.g. 51.5072',
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      validator: _validateCoordinate,
                    ),
                    const SizedBox(height: 15),
                    _formField(
                      controller: longitudeController,
                      label: 'Longitude (optional)',
                      hint: 'e.g. -0.1276',
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      validator: _validateCoordinate,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final name = nameController.text.trim();
                final description =
                    descriptionController.text.trim();
                final address = addressController.text.trim();

                final latitudeText =
                    latitudeController.text.trim();
                final longitudeText =
                    longitudeController.text.trim();

                final latitude = latitudeText.isEmpty
                    ? null
                    : double.tryParse(latitudeText);

                final longitude = longitudeText.isEmpty
                    ? null
                    : double.tryParse(longitudeText);

                try {
                  if (isEditing) {
                    await _database.updatePlace(
                      place.id,
                      name: name,
                      description: description,
                      address: address,
                      latitude: latitude,
                      longitude: longitude,
                    );
                  } else {
                    await _database.insertPlace(
                      name: name,
                      description: description,
                      address: address,
                      latitude: latitude,
                      longitude: longitude,
                    );
                  }

                  if (!dialogContext.mounted) return;

                  Navigator.of(dialogContext).pop();

                  if (!mounted) return;

                  await _loadPlaces();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing
                            ? 'Place updated successfully.'
                            : 'Place saved successfully.',
                      ),
                    ),
                  );
                } catch (error) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Could not save place: $error',
                      ),
                    ),
                  );
                }
              },
              child: Text(
                isEditing ? 'Save changes' : 'Save place',
              ),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
  }

  String? _validateCoordinate(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    if (double.tryParse(text) == null) {
      return 'Enter a valid number';
    }

    return null;
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    bool required = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: charcoal,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: muted),
        hintStyle: const TextStyle(
          color: muted,
          fontSize: 12,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: card),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: card),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: accent),
        ),
      ),
      validator: validator ??
          (required
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a place name';
                  }
                  return null;
                }
              : null),
    );
  }

  Future<void> _deletePlace(Place place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: background,
          title: const Text(
            'Delete this place?',
            style: TextStyle(color: charcoal),
          ),
          content: Text(
            'Are you sure you want to delete "${place.name}"?',
            style: const TextStyle(color: muted),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      final photos =
          await _database.getPhotosForPlace(place.id);

      for (final photo in photos) {
        final file = File(photo.filePath);

        if (await file.exists()) {
          await file.delete();
        }
      }

      await _database.deletePlace(place.id);
      await _loadPlaces();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Place deleted.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete place: $error'),
        ),
      );
    }
  }

  // MEMORIES CONNECTED TO A PLACE

  Widget _buildPlaceMemories(List<Memory> memories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'MEMORIES CONNECTED TO THIS PLACE',
              style: TextStyle(
                color: accent,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${memories.length}',
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (memories.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.bookmark_border,
                  color: accent,
                  size: 22,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No memories are connected to this place yet.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...memories.map(
            (memory) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bookmark_outline,
                        color: accent,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          memory.title,
                          style: const TextStyle(
                            color: charcoal,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (memory.description.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      memory.description,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(memory.date),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showPlaceDetails(Place place) async {
    var photos = await _database.getPhotosForPlace(place.id);
    final memories = await _database.getMemoriesForPlace(place.id);

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: background,
              title: Text(
                place.name,
                style: const TextStyle(
                  color: charcoal,
                  fontSize: 22,
                ),
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'PHOTO GALLERY',
                            style: TextStyle(
                              color: accent,
                              fontSize: 10,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            '${photos.length} '
                            '${photos.length == 1 ? 'photo' : 'photos'}',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (photos.isEmpty)
                        Container(
                          height: 125,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                color: accent,
                                size: 35,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No photos added yet',
                                style: TextStyle(color: muted),
                              ),
                            ],
                          ),
                        )
                      else
                        SizedBox(
                          height: 155,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: photos.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final photo = photos[index];

                              return SizedBox(
                                width: 145,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            child: Image.file(
                                              File(photo.filePath),
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (_, _, _) =>
                                                      const ColoredBox(
                                                color: card,
                                                child: Icon(
                                                  Icons
                                                      .broken_image_outlined,
                                                  color: muted,
                                                  size: 35,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 5,
                                            right: 5,
                                            child: IconButton(
                                              tooltip: 'Delete photo',
                                              onPressed: () async {
                                                await _deletePlacePhoto(
                                                  place,
                                                  photo,
                                                );

                                                final updated =
                                                    await _database
                                                        .getPhotosForPlace(
                                                  place.id,
                                                );

                                                if (dialogContext.mounted) {
                                                  setDialogState(() {
                                                    photos = updated;
                                                  });
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.white,
                                              ),
                                              style: IconButton.styleFrom(
                                                backgroundColor:
                                                    Colors.black54,
                                              ),
                                            ),
                                          ),
                                          if (photo.isCover)
                                            const Positioned(
                                              left: 5,
                                              top: 5,
                                              child: Chip(
                                                label: Text(
                                                  'COVER',
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                backgroundColor: accent,
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    TextButton(
                                      onPressed: photo.isCover
                                          ? null
                                          : () async {
                                              await _setCoverPhoto(
                                                place,
                                                photo,
                                              );

                                              final updated =
                                                  await _database
                                                      .getPhotosForPlace(
                                                place.id,
                                              );

                                              if (dialogContext.mounted) {
                                                setDialogState(() {
                                                  photos = updated;
                                                });
                                              }
                                            },
                                      child: Text(
                                        photo.isCover
                                            ? 'Cover photo'
                                            : 'Set as cover',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isPickingPhotos
                            ? null
                            : () async {
                                await _addPhotos(place);

                                final updated =
                                    await _database.getPhotosForPlace(
                                  place.id,
                                );

                                if (dialogContext.mounted) {
                                  setDialogState(() {
                                    photos = updated;
                                  });
                                }
                              },
                        icon: _isPickingPhotos
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: accent,
                                ),
                              )
                            : const Icon(
                                Icons.add_photo_alternate_outlined,
                              ),
                        label: const Text('Add photos'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: charcoal,
                          side: const BorderSide(color: accent),
                        ),
                      ),
                      const SizedBox(height: 22),

                      _buildPlaceMemories(memories),

                      const SizedBox(height: 22),
                      if (place.description.isNotEmpty) ...[
                        const Text(
                          'ABOUT THIS PLACE',
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          place.description,
                          style: const TextStyle(
                            color: charcoal,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (place.address.isNotEmpty) ...[
                        const Text(
                          'ADDRESS',
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          place.address,
                          style: const TextStyle(color: charcoal),
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (place.latitude != null &&
                          place.longitude != null) ...[
                        const Text(
                          'COORDINATES',
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${place.latitude}, ${place.longitude}',
                          style: const TextStyle(color: charcoal),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: muted),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _showPlaceForm(place: place);
                  },
                  child: const Text('Edit place'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _buildPlaceCard(Place place) {
    final cover = _coverPhotos[place.id];

    return Card(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => _showPlaceDetails(place),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 75,
                  height: 75,
                  child: cover != null
                      ? Image.file(
                          File(cover.filePath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeIcon(),
                        )
                      : _placeIcon(),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        color: charcoal,
                        fontSize: 17,
                      ),
                    ),
                    if (place.address.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        place.address,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (place.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        place.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 9),
                    Text(
                      'Added ${_formatDate(place.createdAt)}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Place options',
                icon: const Icon(
                  Icons.more_vert,
                  color: muted,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showPlaceForm(place: place);
                  } else if (value == 'delete') {
                    _deletePlace(place);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeIcon() {
    return Container(
      color: background,
      child: const Icon(
        Icons.location_on_outlined,
        color: accent,
        size: 30,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            width: 95,
            height: 95,
            decoration: const BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.map_outlined,
              size: 46,
              color: accent,
            ),
          ),
          const SizedBox(height: 22),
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
            'Save meaningful destinations, favourite corners, '
            'places you have visited and locations connected '
            'to your memories.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.7,
              color: muted,
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () => _showPlaceForm(),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add your first place'),
            style: OutlinedButton.styleFrom(
              foregroundColor: charcoal,
              side: const BorderSide(color: accent),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: charcoal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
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
            constraints: const BoxConstraints(maxWidth: 700),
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
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () => _showPlaceForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add a place'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                        color: accent,
                      ),
                    ),
                  )
                else if (_places.isEmpty)
                  _buildEmptyState()
                else ...[
                  Text(
                    '${_places.length} '
                    '${_places.length == 1 ? 'place' : 'places'} collected',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ..._places.map(_buildPlaceCard),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
