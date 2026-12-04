
import 'package:flutter/material.dart';

import 'screens/memories_screen.dart';
import 'screens/collections_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const ArchiveApp());
}

class ArchiveApp extends StatelessWidget {
  const ArchiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF7F4EE);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ARCHIVE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9A8871),
          surface: background,
        ),
        fontFamily: 'Georgia',
      ),
      home: const ArchiveHome(),
    );
  }
}

// --------------------------------------------------
// ARCHIVE HOME
// --------------------------------------------------

class ArchiveHome extends StatefulWidget {
  const ArchiveHome({super.key});

  @override
  State<ArchiveHome> createState() => _ArchiveHomeState();
}

class _ArchiveHomeState extends State<ArchiveHome> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const accent = Color(0xFFAA9275);

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 850;

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isWide)
                  ArchiveSidebar(
                    selectedIndex: _selectedIndex,
                    onItemSelected: (index) {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  ),
                Expanded(
                  child: _buildSelectedContent(isWide),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex == 5
                      ? 4
                      : (_selectedIndex <= 3 ? _selectedIndex : 0),
                  backgroundColor: const Color(0xFFF7F4EE),
                  indicatorColor: const Color(0xFFECE6DB),
                  onDestinationSelected: (index) {
                    setState(() {
                      _selectedIndex = index == 4 ? 5 : index;
                    });
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.photo_library_outlined),
                      label: 'Memories',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.collections_bookmark_outlined),
                      label: 'Collections',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.edit_note_outlined),
                      label: 'Notes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      label: 'Settings',
                    ),
                  ],
                ),
        );
      },
    );
  }

  // --------------------------------------------------
  // SELECTED SCREEN
  // --------------------------------------------------

  Widget _buildSelectedContent(bool isWide) {
    switch (_selectedIndex) {
      case 0:
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 56 : 24,
            vertical: 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 65),
              _buildWelcome(),
              const SizedBox(height: 40),
              _buildQuickActions(context),
              const SizedBox(height: 52),
              _buildCollections(),
              const SizedBox(height: 48),
              _buildRecentSection(),
              const SizedBox(height: 40),
              const Text(
                'ARCHIVE — Your life, kept close.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );

      case 1:
        return const MemoriesScreen();

      case 2:
        return const CollectionsScreen();

      case 3:
        return const NotesScreen();

      case 5:
        return const SettingsScreen();

      default:
        return const Center(
          child: Text('Search is coming soon.'),
        );
    }
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    return Row(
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
          onPressed: () {},
          icon: const Icon(Icons.account_circle_outlined),
          iconSize: 29,
          color: charcoal,
          tooltip: 'Profile',
        ),
      ],
    );
  }

  // --------------------------------------------------
  // WELCOME SECTION
  // --------------------------------------------------

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        Text(
          'A quiet place for everything you want to keep.',
          style: TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 14,
            color: muted,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // QUICK ACTIONS
  // --------------------------------------------------

  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Your archive creation space is coming soon.',
                ),
              ),
            );
          },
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
          onPressed: () {},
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
    );
  }

  // --------------------------------------------------
  // COLLECTIONS
  // --------------------------------------------------

  Widget _buildCollections() {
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Your collections',
          'A place for everything',
        ),
        const SizedBox(height: 22),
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

            return InkWell(
              onTap: () {
                if (index == 0) {
                  setState(() {
                    _selectedIndex = 1;
                  });
                } else if (index == 1) {
                  setState(() {
                    _selectedIndex = 3;
                  });
                }
              },
              borderRadius: BorderRadius.circular(5),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          item.$4,
                          color: charcoal,
                          size: 23,
                        ),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                            fontFamily: 'sans-serif',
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
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // RECENTLY ADDED
  // --------------------------------------------------

  Widget _buildRecentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Recently added',
          'Your latest memories',
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFE5DED2),
            ),
            borderRadius: BorderRadius.circular(5),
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
                  fontFamily: 'sans-serif',
                  color: muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SECTION TITLE
  // --------------------------------------------------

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
            fontFamily: 'sans-serif',
            fontSize: 12,
            color: muted,
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// ARCHIVE SIDEBAR
// --------------------------------------------------

class ArchiveSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const ArchiveSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 235,
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Color(0xFFE8E1D6),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 38,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ARCHIVE',
            style: TextStyle(
              fontSize: 20,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
              color: Color(0xFF33332F),
            ),
          ),
          const SizedBox(height: 65),
          SidebarItem(
            icon: Icons.home_outlined,
            label: 'Home',
            selected: selectedIndex == 0,
            onTap: () => onItemSelected(0),
          ),
          SidebarItem(
            icon: Icons.photo_library_outlined,
            label: 'Memories',
            selected: selectedIndex == 1,
            onTap: () => onItemSelected(1),
          ),
          SidebarItem(
            icon: Icons.collections_bookmark_outlined,
            label: 'Collections',
            selected: selectedIndex == 2,
            onTap: () => onItemSelected(2),
          ),
          SidebarItem(
            icon: Icons.edit_note_outlined,
            label: 'Notes',
            selected: selectedIndex == 3,
            onTap: () => onItemSelected(3),
          ),
          SidebarItem(
            icon: Icons.search,
            label: 'Search',
            selected: selectedIndex == 4,
            onTap: () => onItemSelected(4),
          ),
          const Spacer(),
          const Divider(
            color: Color(0xFFE8E1D6),
          ),
          SidebarItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            selected: selectedIndex == 5,
            onTap: () => onItemSelected(5),
          ),
          const SizedBox(height: 15),
          const Text(
            'VERSION 0.1.0',
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 1.5,
              color: Color(0xFF858078),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SIDEBAR ITEM
// --------------------------------------------------

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected
            ? const Color(0xFFECE6DB)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          leading: Icon(
            icon,
            size: 20,
            color: const Color(0xFF33332F),
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF33332F),
              fontWeight: selected
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
