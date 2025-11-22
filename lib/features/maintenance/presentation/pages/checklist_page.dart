import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MaintenanceChecklistPage extends StatelessWidget {
  const MaintenanceChecklistPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchChecklist() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/maintenance/checklist');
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
      title: 'Maintenance Checklist',
      fetchData: _fetchChecklist,
      addButtonLabel: 'Add Item',
      onAdd: () {
        // TODO: Add checklist item
      },
      itemBuilder: (item) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: Icon(item['completed'] == true ? Icons.check_circle : Icons.radio_button_unchecked),
          title: Text(item['task'] ?? 'Unknown'),
          subtitle: Text('Due: ${item['due_date'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

