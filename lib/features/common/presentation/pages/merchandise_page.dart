import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MerchandisePage extends StatelessWidget {
  const MerchandisePage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchMerchandise() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/merchandise');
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
      title: 'Merchandise',
      fetchData: _fetchMerchandise,
      addButtonLabel: 'Add Item',
      onAdd: () {
        // TODO: Add merchandise
      },
      itemBuilder: (item) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.shopping_bag),
          title: Text(item['name'] ?? 'Unknown'),
          subtitle: Text('Price: ₹${item['price'] ?? '0'}\nStock: ${item['stock'] ?? '0'}'),
        ),
      ),
    );
  }
}

