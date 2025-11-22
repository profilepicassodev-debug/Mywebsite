import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class EnquiriesPage extends StatelessWidget {
  const EnquiriesPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchEnquiries() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/enquiries');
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
      title: 'Enquiries',
      fetchData: _fetchEnquiries,
      addButtonLabel: 'New Enquiry',
      onAdd: () {
        // TODO: Show add enquiry form
      },
      itemBuilder: (enquiry) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.phone),
          title: Text(enquiry['name'] ?? 'Unknown'),
          subtitle: Text('${enquiry['phone'] ?? ''}\n${enquiry['email'] ?? ''}'),
          trailing: Chip(
            label: Text(enquiry['status'] ?? 'new'),
          ),
        ),
      ),
    );
  }
}

