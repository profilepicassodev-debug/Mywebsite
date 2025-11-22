import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class LeavesPage extends StatelessWidget {
  const LeavesPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchLeaves() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/trainer/leave_applications');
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
      title: 'Leave Applications',
      fetchData: _fetchLeaves,
      itemBuilder: (leave) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text(leave['staff_name'] ?? 'Unknown'),
          subtitle: Text('${leave['start_date'] ?? ''} to ${leave['end_date'] ?? ''}\nReason: ${leave['reason'] ?? ''}'),
          trailing: Chip(label: Text(leave['status'] ?? 'pending')),
        ),
      ),
    );
  }
}

