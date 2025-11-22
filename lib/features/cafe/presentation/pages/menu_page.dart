import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchMenu() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/cafe/menu');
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
      title: 'Menu',
      fetchData: _fetchMenu,
      addButtonLabel: 'Add Item',
      onAdd: () {
        // TODO: Add menu item
      },
      itemBuilder: (item) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.restaurant),
          title: Text(item['name'] ?? 'Unknown'),
          subtitle: Text(item['description'] ?? ''),
          trailing: Text('₹${item['price'] ?? '0'}'),
        ),
      ),
    );
  }
}

