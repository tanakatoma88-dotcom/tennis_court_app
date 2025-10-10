// lib/screens/app_settings_screen.dart
import 'package:flutter/material.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  // --- State variables for the settings ---
  bool _pushNotificationsEnabled = true;
  String _selectedTheme = 'System'; // 'System', 'Light', 'Dark'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The AppBar uses the modern transparent style
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // Ensures back button is white
      ),
      // The body is inside a Container with the background image
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/back11.jpg"), // Consistent background
            fit: BoxFit.cover,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // --- Notifications Section ---
            _buildSectionHeader('Notifications'),
            _buildSettingsContainer(
              child: _buildSwitchRow(
                title: 'Push Notifications',
                subtitle: 'Receive updates on match schedules and news',
                value: _pushNotificationsEnabled,
                onChanged: (newValue) {
                  setState(() {
                    _pushNotificationsEnabled = newValue;
                    // TODO: Add logic to save this preference
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // --- Appearance Section ---
            _buildSectionHeader('Appearance'),
            _buildSettingsContainer(
              child: _buildDropdownRow(
                title: 'Theme',
                subtitle: 'Choose how the app looks',
                value: _selectedTheme,
                items: ['System', 'Light', 'Dark'],
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedTheme = newValue;
                      // TODO: Add logic to apply the theme and save preference
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            // --- About Section ---
            _buildSectionHeader('About'),
            _buildSettingsContainer(
              child: Column(
                children: [
                  _buildNavigationRow(
                    title: 'Privacy Policy',
                    onTap: () {
                      // TODO: Navigate to Privacy Policy screen or URL
                    },
                  ),
                  _buildNavigationRow(
                    title: 'Terms of Service',
                    onTap: () {
                      // TODO: Navigate to Terms of Service screen or URL
                    },
                  ),
                  _buildNavigationRow(
                    title: 'Version',
                    trailing: const Text('1.0.0', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    onTap: () {}, // No action needed
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to build the semi-transparent container for setting rows
  Widget _buildSettingsContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: child,
    );
  }

  /// Helper to build section headers (e.g., "Notifications")
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 12.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.9),
          fontWeight: FontWeight.bold,
          fontSize: 14,
          letterSpacing: 1.2,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
        ),
      ),
    );
  }

  /// Builds a row with a title, subtitle, and a switch
  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.7))),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: Colors.green.withOpacity(0.5),
        activeThumbColor: Colors.greenAccent,
      ),
    );
  }

  /// Builds a row with a title, subtitle, and a dropdown menu
  Widget _buildDropdownRow({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.7))),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        dropdownColor: Colors.black.withOpacity(0.8),
        underline: Container(), // Removes the default underline
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
        items: items.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
      ),
    );
  }

  /// Builds a row that navigates to another screen or shows info
  Widget _buildNavigationRow({required String title, VoidCallback? onTap, Widget? trailing}) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
      onTap: onTap,
    );
  }
}
