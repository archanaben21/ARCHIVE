
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onLock;

  const SettingsScreen({
    super.key,
    required this.onLock,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const accent = Color(0xFFAA9275);
  static const background = Color(0xFFF7F4EE);

  bool _notificationsEnabled = false;

  void _showInfoDialog({
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Georgia',
            color: charcoal,
            fontSize: 22,
            fontWeight: FontWeight.normal,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: muted,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: accent),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppearanceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: background,
        title: const Text(
          'Appearance',
          style: TextStyle(
            fontFamily: 'Georgia',
            color: charcoal,
            fontWeight: FontWeight.normal,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              value: 'Light',
              groupValue: 'Light',
              activeColor: accent,
              title: const Text(
                'Light',
                style: TextStyle(color: charcoal),
              ),
              subtitle: const Text(
                'The current ARCHIVE appearance',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              onChanged: (_) {},
            ),
            const SizedBox(height: 8),
            const Text(
              'Additional appearance options will be introduced in a future update.',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: accent),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: background,
          title: const Text(
            'Notifications',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: charcoal,
              fontWeight: FontWeight.normal,
            ),
          ),
          content: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: accent,
            title: const Text(
              'Enable reminders',
              style: TextStyle(color: charcoal),
            ),
            subtitle: const Text(
              'Control whether ARCHIVE reminders are enabled.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            value: _notificationsEnabled,
            onChanged: (value) {
              setDialogState(() {
                _notificationsEnabled = value;
              });
              setState(() {});
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: accent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyDialog() {
    _showInfoDialog(
      title: 'Privacy & Security',
      message:
          'ARCHIVE is designed as a private personal collection.\n\n'
          'Your memories, notes, places and interests are stored locally '
          'on this device using the app database.\n\n'
          'Your app PIN helps protect access to ARCHIVE.\n\n'
          'Encryption and additional privacy controls are planned '
          'as part of future development.',
    );
  }

  void _showStorageDialog() {
    _showInfoDialog(
      title: 'Data & Storage',
      message:
          'ARCHIVE stores your personal collection on your device.\n\n'
          'Your collection includes:\n\n'
          '• Memories and their descriptions\n'
          '• Memory photographs\n'
          '• Notes and journal entries\n'
          '• Places and their photographs\n'
          '• Personal interests\n'
          '• Collections\n\n'
          'Storage usage details and backup options will be added '
          'in a future update.',
    );
  }

  void _showAboutDialog() {
    _showInfoDialog(
      title: 'About ARCHIVE',
      message:
          'ARCHIVE — A personal collection of life.\n\n'
          'Version 0.1.0\n\n'
          'A private space to preserve memories, photographs, '
          'places, notes and the little details that make life yours.\n\n'
          'Made to keep your personal collection together.',
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: Icon(
          icon,
          size: 25,
          color: charcoal,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 17,
            color: charcoal,
            fontWeight: FontWeight.normal,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: muted,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLockItem() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_person_outlined,
            size: 25,
            color: charcoal,
          ),
          const SizedBox(width: 18),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lock ARCHIVE',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 17,
                    color: charcoal,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Require your PIN to open your collection again',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Lock ARCHIVE',
            onPressed: widget.onLock,
            icon: const Icon(
              Icons.lock_outline,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 34,
              color: charcoal,
              fontWeight: FontWeight.normal,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Make ARCHIVE feel like your own.',
            style: TextStyle(
              fontSize: 14,
              color: muted,
            ),
          ),
          const SizedBox(height: 35),

          _buildSettingItem(
            icon: Icons.person_outline,
            title: 'Profile',
            subtitle: 'Personal information and account details',
            onTap: () => _showInfoDialog(
              title: 'Profile',
              message:
                  'Your personal ARCHIVE profile settings will '
                  'be available here in a future update.',
            ),
          ),

          _buildSettingItem(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Customise your experience',
            onTap: _showAppearanceDialog,
          ),

          _buildSettingItem(
            icon: Icons.notifications_none,
            title: 'Notifications',
            subtitle: _notificationsEnabled
                ? 'Reminders enabled'
                : 'Reminders disabled',
            onTap: _showNotificationsDialog,
          ),

          _buildSettingItem(
            icon: Icons.lock_outline,
            title: 'Privacy',
            subtitle: 'Your memories, your privacy',
            onTap: _showPrivacyDialog,
          ),

          _buildSettingItem(
            icon: Icons.storage_outlined,
            title: 'Data & Storage',
            subtitle: 'Learn about your stored collection',
            onTap: _showStorageDialog,
          ),

          _buildLockItem(),

          _buildSettingItem(
            icon: Icons.info_outline,
            title: 'About ARCHIVE',
            subtitle: 'Version 0.1.0',
            onTap: _showAboutDialog,
          ),
        ],
      ),
    );
  }
}
