import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class AdminMembersPage extends StatelessWidget {
  const AdminMembersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchMembers() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/admin/members');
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
      title: 'Members',
      fetchData: _fetchMembers,
      addButtonLabel: 'Add Member',
      onAdd: () {
        // TODO: Add member
      },
      itemBuilder: (member) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(member['name'] ?? 'Unknown'),
          subtitle: Text('${member['email'] ?? ''}\n${member['phone'] ?? ''}'),
          trailing: Chip(label: Text(member['status'] ?? 'active')),
        ),
      ),
    );
  }
}

