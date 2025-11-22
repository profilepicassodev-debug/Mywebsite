import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class TrainerPTSessionsPage extends StatelessWidget {
  const TrainerPTSessionsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchSessions() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/trainer/pt_sessions');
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
      title: 'My PT Sessions',
      fetchData: _fetchSessions,
      itemBuilder: (session) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.fitness_center),
          title: Text('Member: ${session['member_name'] ?? 'N/A'}'),
          subtitle: Text('Date: ${session['date'] ?? 'N/A'}\nTime: ${session['time'] ?? 'N/A'}'),
          trailing: Chip(label: Text(session['status'] ?? 'scheduled')),
        ),
      ),
    );
  }
}

