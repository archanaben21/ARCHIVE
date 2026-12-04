
import 'package:flutter/material.dart';

import 'auth/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/setup_pin_screen.dart';
import 'screens/memories_screen.dart';
import 'screens/collections_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const AuthGate(),
    );
  }
}

// --------------------------------------------------
// AUTHENTICATION GATE
// --------------------------------------------------

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate>
    with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _needsSetup = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAuthentication();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Lock when the app enters the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _lockApp();
    }
  }

  Future<void> _checkAuthentication() async {
    try {
      final hasPin = await AuthService.instance.hasPin();

      if (!mounted) return;

      setState(() {
        _needsSetup = !hasPin;
        _isAuthenticated = false;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            'ARCHIVE could not access secure storage on this device.';
      });
    }
  }

  void _completeSetup() {
    setState(() {
      _needsSetup = false;
      _isAuthenticated = true;
    });
  }

  void _completeLogin() {
    setState(() {
      _isAuthenticated = true;
    });
  }

  void _lockApp() {
    if (!_isAuthenticated || !mounted) return;

    setState(() {
      _isAuthenticated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7F4EE),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFAA9275),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F4EE),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 45,
                  color: Color(0xFFAA9275),
                ),
                const SizedBox(height: 20),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _checkAuthentication,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isAuthenticated) {
      return ArchiveHome(
        onLock: _lockApp,
      );
    }

    if (_needsSetup) {
      return SetupPinScreen(
        onComplete: _completeSetup,
      );
    }

    return LoginScreen(
      onAuthenticated: _completeLogin,
    );
  }
}

// --------------------------------------------------
// ARCHIVE HOME
// --------------------------------------------------

class ArchiveHome extends StatefulWidget {
  final VoidCallback onLock;

  const ArchiveHome({
    super.key,
    required this.onLock,
  });

  @override
  State<ArchiveHome> createState() => _ArchiveHomeState();
}

class _ArchiveHomeState extends State<ArchiveHome> {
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
                  child: _buildSelectedContent(),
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

  Widget _buildSelectedContent() {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );

      case 1:
        return const MemoriesScreen();

      case 2:
        return const CollectionsScreen();

      case 3:
        return const NotesScreen();

      case 5:
        return SettingsScreen(
          onLock: widget.onLock,
        );

      default:
        return const Center(
          child: Text('Search is coming soon.'),
        );
    }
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
