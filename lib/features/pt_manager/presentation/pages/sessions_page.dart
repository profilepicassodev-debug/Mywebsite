import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class PTSessionsPage extends StatelessWidget {
  const PTSessionsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchSessions() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/pt_manager/sessions');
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
      title: 'PT Sessions',
      fetchData: _fetchSessions,
      addButtonLabel: 'Add Session',
      onAdd: () {
        // TODO: Navigate to add session
      },
      itemBuilder: (session) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.fitness_center),
          title: Text('Member: ${session['member_name'] ?? 'N/A'}'),
          subtitle: Text('Trainer: ${session['trainer_name'] ?? 'N/A'}\nDate: ${session['date'] ?? 'N/A'}'),
          trailing: Chip(label: Text(session['status'] ?? 'active')),
        ),
      ),
    );
  }
}

