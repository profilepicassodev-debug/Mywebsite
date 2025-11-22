import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class RegistrationsPage extends StatelessWidget {
  const RegistrationsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchRegistrations() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/front-desk/registrations');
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
      title: 'Registrations',
      fetchData: _fetchRegistrations,
      addButtonLabel: 'New Registration',
      onAdd: () {
        // TODO: Navigate to registration form
      },
      itemBuilder: (registration) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person_add),
          title: Text(registration['name'] ?? 'Unknown'),
          subtitle: Text('${registration['email'] ?? ''}\n${registration['phone'] ?? ''}'),
          trailing: Chip(
            label: Text(registration['status'] ?? 'pending'),
          ),
        ),
      ),
    );
  }
}

