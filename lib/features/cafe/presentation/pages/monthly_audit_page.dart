import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MonthlyAuditPage extends StatelessWidget {
  const MonthlyAuditPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchAudits() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/cafe/monthly_audit');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return GenericListPage<Map<String, dynamic>>(
      title: 'Monthly Audit',
      fetchData: _fetchAudits,
      addButtonLabel: 'New Audit',
      onAdd: () {
        // TODO: Create audit
      },
      itemBuilder: (audit) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.assessment),
          title: Text('Month: ${audit['month'] ?? 'N/A'}'),
          subtitle: Text('Date: ${audit['date'] ?? 'N/A'}'),
          trailing: const Icon(Icons.arrow_forward),
        ),
      ),
    );
  }
}

