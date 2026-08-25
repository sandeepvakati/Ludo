/// Settings Screen
/// Game settings and preferences

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            backgroundColor: Colors.purple.shade400,
            foregroundColor: Colors.white,
          ),
          body: ListView(
            children: [
              // Sound Settings Section
              _buildSectionHeader('Sound & Feedback'),
              
              SwitchListTile(
                title: const Text('Sound Effects'),
                subtitle: const Text('Enable game sound effects'),
                secondary: const Icon(Icons.volume_up),
                value: provider.soundEnabled,
                onChanged: (value) {
                  provider.toggleSound();
                  provider.saveSettings();
                },
              ),
              
              SwitchListTile(
                title: const Text('Background Music'),
                subtitle: const Text('Play background music'),
                secondary: const Icon(Icons.music_note),
                value: provider.musicEnabled,
                onChanged: (value) {
                  provider.toggleMusic();
                  provider.saveSettings();
                },
              ),
              
              SwitchListTile(
                title: const Text('Vibration'),
                subtitle: const Text('Haptic feedback on actions'),
                secondary: const Icon(Icons.vibration),
                value: provider.vibrationEnabled,
                onChanged: (value) {
                  provider.toggleVibration();
                  provider.saveSettings();
                },
              ),
              
              const Divider(),
              
              // Theme Section
              _buildSectionHeader('Theme'),
              
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.palette, color: Colors.purple.shade400),
                ),
                title: const Text('App Theme'),
                subtitle: Text(['Classic', 'Dark', 'Neon'][provider.selectedTheme]),
                trailing: DropdownButton<int>(
                  value: provider.selectedTheme,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Classic')),
                    DropdownMenuItem(value: 1, child: Text('Dark')),
                    DropdownMenuItem(value: 2, child: Text('Neon')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      provider.setTheme(value);
                      provider.saveSettings();
                    }
                  },
                ),
              ),
              
              const Divider(),
              
              // Game Rules Section
              _buildSectionHeader('Game Rules'),
              
              SwitchListTile(
                title: const Text('Triple Six Skip'),
                subtitle: const Text('Skip turn after rolling three 6s'),
                secondary: const Icon(Icons.skip_next),
                value: GameConfig.tripleSixSkip,
                onChanged: (value) {
                  GameConfig.tripleSixSkip = value;
                },
              ),
              
              SwitchListTile(
                title: const Text('Strict Mode'),
                subtitle: const Text('Require exact roll to finish'),
                secondary: const Icon(Icons.rule),
                value: GameConfig.strictMode,
                onChanged: (value) {
                  GameConfig.strictMode = value;
                },
              ),
              
              SwitchListTile(
                title: const Text('Auto-Move Single Token'),
                subtitle: const Text('Automatically move when only one option'),
                secondary: const Icon(Icons.autorenew),
                value: GameConfig.autoMoveSingleToken,
                onChanged: (value) {
                  GameConfig.autoMoveSingleToken = value;
                },
              ),
              
              const Divider(),
              
              // About Section
              _buildSectionHeader('About'),
              
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Version'),
                subtitle: const Text('1.0.0'),
              ),
              
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Privacy Policy'),
                subtitle: const Text('View our privacy policy'),
                onTap: () {
                  // Navigate to privacy policy URL
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Privacy Policy URL would open here')),
                  );
                },
              ),
              
              const SizedBox(height: 20),
              
              // Reset button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset All Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => _confirmReset(provider),
                ),
              ),
              
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
  
  void _confirmReset(GameProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to default?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Reset settings
              provider.setTheme(0);
              provider.toggleSound(); // Toggle twice to ensure true
              if (!provider.soundEnabled) provider.toggleSound();
              if (provider.musicEnabled) provider.toggleMusic();
              if (!provider.vibrationEnabled) provider.toggleVibration();
              provider.saveSettings();
              
              GameConfig.tripleSixSkip = true;
              GameConfig.strictMode = false;
              GameConfig.autoMoveSingleToken = true;
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to default')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
