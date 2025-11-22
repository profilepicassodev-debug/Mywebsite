import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class CashHandoverPage extends StatelessWidget {
  const CashHandoverPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchHandovers() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/accountant/cash-handover');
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
      title: 'Cash Handover',
      fetchData: _fetchHandovers,
      addButtonLabel: 'Add Handover',
      onAdd: () {
        // TODO: Add cash handover
      },
      itemBuilder: (handover) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.attach_money),
          title: Text('Amount: ₹${handover['amount'] ?? '0'}'),
          subtitle: Text('From: ${handover['from_staff'] ?? 'N/A'}\nTo: ${handover['to_staff'] ?? 'N/A'}\nDate: ${handover['date'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

