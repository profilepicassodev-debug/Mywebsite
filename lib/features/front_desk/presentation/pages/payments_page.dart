import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class FrontDeskPaymentsPage extends StatelessWidget {
  const FrontDeskPaymentsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchPayments() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/payments');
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
      title: 'Payments',
      fetchData: _fetchPayments,
      addButtonLabel: 'Add Payment',
      onAdd: () {
        // TODO: Add payment
      },
      itemBuilder: (payment) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.payment),
          title: Text('Member: ${payment['member_name'] ?? 'N/A'}'),
          subtitle: Text('Amount: ₹${payment['amount'] ?? '0'}\nDate: ${payment['date'] ?? 'N/A'}'),
          trailing: Chip(label: Text(payment['status'] ?? 'pending')),
        ),
      ),
    );
  }
}

