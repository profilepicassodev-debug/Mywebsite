import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class LeaveApprovalsPage extends StatelessWidget {
  const LeaveApprovalsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchLeaves() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/trainer/leave_applications', queryParams: {'status': 'pending'});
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
      title: 'Leave Approvals',
      fetchData: _fetchLeaves,
      itemBuilder: (leave) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text(leave['trainer_name'] ?? 'Unknown'),
          subtitle: Text('${leave['start_date'] ?? ''} to ${leave['end_date'] ?? ''}\nReason: ${leave['reason'] ?? ''}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: () {
                  // TODO: Approve leave
                },
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () {
                  // TODO: Reject leave
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

