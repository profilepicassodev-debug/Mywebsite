import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class CallAssignmentPage extends StatelessWidget {
  const CallAssignmentPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchCallAssignments() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/front-desk/call-assignments');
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
      title: 'Call Assignments',
      fetchData: _fetchCallAssignments,
      addButtonLabel: 'Assign Call',
      onAdd: () {
        // TODO: Assign call
      },
      itemBuilder: (assignment) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.phone),
          title: Text('Enquiry: ${assignment['enquiry_name'] ?? 'N/A'}'),
          subtitle: Text('Counsellor: ${assignment['counsellor_name'] ?? 'N/A'}\nStatus: ${assignment['status'] ?? 'pending'}'),
        ),
      ),
    );
  }
}

