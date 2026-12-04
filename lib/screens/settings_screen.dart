
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onLock;

  const SettingsScreen({
    super.key,
    required this.onLock,
  });

  static const charcoal = Color(0xFF33332F);
  static const muted = Color(0xFF858078);
  static const card = Color(0xFFECE6DB);
  static const accent = Color(0xFFAA9275);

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
              fontSize: 34,
              color: charcoal,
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
            Icons.person_outline,
            'Profile',
            'Manage your personal information',
          ),

          _buildSettingItem(
            Icons.palette_outlined,
            'Appearance',
            'Customise your experience',
          ),

          _buildSettingItem(
            Icons.notifications_none,
            'Notifications',
            'Manage your reminders',
          ),

          _buildSettingItem(
            Icons.lock_outline,
            'Privacy',
            'Your memories, your privacy',
          ),

          // MANUAL APP LOCK
          Container(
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
                  onPressed: onLock,
                  icon: const Icon(
                    Icons.lock_outline,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),

          _buildSettingItem(
            Icons.info_outline,
            'About ARCHIVE',
            'Version 0.1.0',
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 25,
            color: charcoal,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    color: charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: muted,
          ),
        ],
      ),
    );
  }
}
