import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MonthlyServiceCallPage extends StatelessWidget {
  const MonthlyServiceCallPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchServiceCalls() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/front_desk/bonus_calls');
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
      title: 'Monthly Service Calls',
      fetchData: _fetchServiceCalls,
      addButtonLabel: 'Add Call',
      onAdd: () {
        // TODO: Add service call
      },
      itemBuilder: (call) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.phone_callback),
          title: Text('Member: ${call['member_name'] ?? 'N/A'}'),
          subtitle: Text('Date: ${call['date'] ?? 'N/A'}\nNotes: ${call['notes'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

