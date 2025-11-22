import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class TransportationRoutesPage extends StatelessWidget {
  const TransportationRoutesPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchRoutes() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/transportation/routes');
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
      title: 'Transportation Routes',
      fetchData: _fetchRoutes,
      addButtonLabel: 'Add Route',
      onAdd: () {
        // TODO: Add route
      },
      itemBuilder: (route) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.directions_bus),
          title: Text(route['name'] ?? 'Unknown'),
          subtitle: Text('From: ${route['start'] ?? 'N/A'}\nTo: ${route['end'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

