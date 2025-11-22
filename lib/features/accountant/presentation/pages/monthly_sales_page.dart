import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';

class MonthlySalesPage extends StatefulWidget {
  const MonthlySalesPage({Key? key}) : super(key: key);

  @override
  State<MonthlySalesPage> createState() => _MonthlySalesPageState();
}

class _MonthlySalesPageState extends State<MonthlySalesPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _sales;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    try {
      final response = await _apiService.get('/accountant/monthly_sales');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sales = data;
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
      appBar: AppBar(title: const Text('Monthly Sales')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSales,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildStatCard('Total Sales', _sales?['totalSales']?.toString() ?? '0', Icons.attach_money),
                  _buildStatCard('New Members', _sales?['newMembers']?.toString() ?? '0', Icons.person_add),
                  _buildStatCard('Renewals', _sales?['renewals']?.toString() ?? '0', Icons.refresh),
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

