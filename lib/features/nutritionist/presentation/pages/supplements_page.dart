import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class SupplementsPage extends StatelessWidget {
  const SupplementsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchSupplements() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/nutritionist/supplements');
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
      title: 'Supplements',
      fetchData: _fetchSupplements,
      addButtonLabel: 'Add Supplement',
      onAdd: () {
        // TODO: Add supplement
      },
      itemBuilder: (supplement) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.medication),
          title: Text(supplement['name'] ?? 'Unknown'),
          subtitle: Text('Stock: ${supplement['stock'] ?? '0'}\nPrice: ₹${supplement['price'] ?? '0'}'),
        ),
      ),
    );
  }
}

