import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({Key? key}) : super(key: key);

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final response = await _apiService.get('/admin/settings');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _settings = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.business),
                    title: const Text('General Settings'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      // TODO: Navigate to general settings
                    },
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Email Settings'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      // TODO: Navigate to email settings
                    },
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.integration_instructions),
                    title: const Text('Integrations'),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () {
                      // TODO: Navigate to integrations
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

