import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class AssistantManagerStaffPage extends StatelessWidget {
  const AssistantManagerStaffPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchStaff() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/assistant-manager/staff');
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
      title: 'Staff',
      fetchData: _fetchStaff,
      itemBuilder: (staff) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(staff['name'] ?? 'Unknown'),
          subtitle: Text('${staff['role'] ?? ''}\n${staff['email'] ?? ''}'),
          trailing: Chip(label: Text(staff['status'] ?? 'active')),
        ),
      ),
    );
  }
}

