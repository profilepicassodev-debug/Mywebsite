import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';

class CounsellorPage extends StatefulWidget {
  const CounsellorPage({Key? key}) : super(key: key);

  @override
  State<CounsellorPage> createState() => _CounsellorPageState();
}

class _CounsellorPageState extends State<CounsellorPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _apiService.get('/front_desk/counsellor_profile');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _profile = data;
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
      appBar: AppBar(title: const Text('Counsellor Profile')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.person, size: 80),
                          const SizedBox(height: 16),
                          Text(_profile?['name'] ?? 'N/A', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text(_profile?['email'] ?? 'N/A'),
                          const SizedBox(height: 16),
                          _buildInfoRow('Total Calls', _profile?['total_calls']?.toString() ?? '0'),
                          _buildInfoRow('Conversions', _profile?['conversions']?.toString() ?? '0'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

