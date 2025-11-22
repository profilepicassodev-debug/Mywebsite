import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class PTSessionsPage extends StatelessWidget {
  const PTSessionsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchSessions() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/accountant/pt_sessions');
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
        // TODO: Navigate to add session form
      },
      itemBuilder: (session) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.fitness_center),
          title: Text('Member: ${session['member_id'] ?? 'N/A'}'),
          subtitle: Text('Trainer: ${session['trainer_id'] ?? 'N/A'}\nDate: ${session['session_date'] ?? 'N/A'}'),
          trailing: Text('₹${session['amount'] ?? '0'}'),
        ),
      ),
    );
  }
}

