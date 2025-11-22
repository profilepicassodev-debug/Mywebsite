import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class FollowUpPage extends StatelessWidget {
  const FollowUpPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchFollowUps() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/front-desk/follow-ups');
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
      title: 'Follow-ups',
      fetchData: _fetchFollowUps,
      addButtonLabel: 'Add Follow-up',
      onAdd: () {
        // TODO: Add follow-up
      },
      itemBuilder: (followUp) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text('Member: ${followUp['member_name'] ?? 'N/A'}'),
          subtitle: Text('Date: ${followUp['follow_up_date'] ?? 'N/A'}\nStatus: ${followUp['status'] ?? 'pending'}'),
        ),
      ),
    );
  }
}

