import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class FollowUpTrackingPage extends StatelessWidget {
  const FollowUpTrackingPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchFollowUps() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/nutritionist/follow_up_tracking');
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
      title: 'Follow-up Tracking',
      fetchData: _fetchFollowUps,
      itemBuilder: (followUp) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text('Member: ${followUp['member_name'] ?? 'N/A'}'),
          subtitle: Text('Follow-up Date: ${followUp['follow_up_date'] ?? 'N/A'}\nStatus: ${followUp['status'] ?? 'pending'}'),
        ),
      ),
    );
  }
}

