import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchUsers() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/admin/users');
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
      title: 'Users',
      fetchData: _fetchUsers,
      addButtonLabel: 'Add User',
      onAdd: () {
        // TODO: Add user
      },
      itemBuilder: (user) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(user['name'] ?? 'Unknown'),
          subtitle: Text('${user['email'] ?? ''}\nRole: ${user['role'] ?? ''}'),
          trailing: Chip(label: Text(user['status'] ?? 'active')),
        ),
      ),
    );
  }
}

