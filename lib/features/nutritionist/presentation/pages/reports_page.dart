import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class NutritionistReportsPage extends StatefulWidget {
  const NutritionistReportsPage({Key? key}) : super(key: key);

  @override
  State<NutritionistReportsPage> createState() => _NutritionistReportsPageState();
}

class _NutritionistReportsPageState extends State<NutritionistReportsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _reports;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final response = await _apiService.get('/nutritionist/reports');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _reports = data;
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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildStatCard('Total Appointments', _reports?['totalAppointments']?.toString() ?? '0', Icons.calendar_today),
                  _buildStatCard('Pending Members', _reports?['pendingMembers']?.toString() ?? '0', Icons.person),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(icon, size: 40),
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

