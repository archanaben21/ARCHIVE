import 'package:flutter/material.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);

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

    return SingleChildScrollView(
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

              return Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(5),
                ),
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
              );
            },
          ),
        ],
      ),
    );
  }
}