import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class AssetChecklistPage extends StatelessWidget {
  const AssetChecklistPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchChecklist() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/cafe/asset_checklist');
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
      title: 'Asset Checklist',
      fetchData: _fetchChecklist,
      addButtonLabel: 'Add Item',
      onAdd: () {
        // TODO: Add checklist item
      },
      itemBuilder: (item) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: Icon(item['checked'] == true ? Icons.check_circle : Icons.radio_button_unchecked),
          title: Text(item['name'] ?? 'Unknown'),
          subtitle: Text('Status: ${item['status'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

