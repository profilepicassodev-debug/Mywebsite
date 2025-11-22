import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class AssistantManagerReportsPage extends StatefulWidget {
  const AssistantManagerReportsPage({Key? key}) : super(key: key);

  @override
  State<AssistantManagerReportsPage> createState() => _AssistantManagerReportsPageState();
}

class _AssistantManagerReportsPageState extends State<AssistantManagerReportsPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final response = await _apiService.get('/assistant-manager/reports');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _reports = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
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
      appBar: AppBar(title: const Text('Reports')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReports,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _reports.length,
                itemBuilder: (context, index) {
                  final report = _reports[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      title: Text(report['title'] ?? 'Report'),
                      subtitle: Text(report['date'] ?? ''),
                      trailing: const Icon(Icons.arrow_forward),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

