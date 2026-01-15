import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // About the App Section
          _buildSectionHeader('About the App'),
          _buildInfoTile(
            title: 'App Name',
            value: 'TikTok Offline',
          ),
          _buildInfoTile(
            title: 'Version',
            value: '2.0.0',
          ),
          _buildInfoTile(
            title: 'Build',
            value: '2',
          ),
          _buildInfoTile(
            title: 'Description',
            value: 'Vertical video app for local videos',
          ),
          
          const SizedBox(height: 32),
          
          // Developers Section
          _buildSectionHeader('Developers'),
          _buildDeveloperTile(
            name: 'ENG MAYA',
            role: 'Developer',
          ),
          _buildDeveloperTile(
            name: 'ENG RAZAN',
            role: 'Developer',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[400],
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      trailing: Text(
        value,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _buildDeveloperTile({
    required String name,
    required String role,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.purple,
        child: Text(
          name.split(' ').map((n) => n[0]).join(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        role,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }
}
