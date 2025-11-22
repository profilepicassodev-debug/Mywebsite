import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class VendorsPage extends StatelessWidget {
  const VendorsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchVendors() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/maintenance/vendors');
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
      title: 'Vendors',
      fetchData: _fetchVendors,
      addButtonLabel: 'Add Vendor',
      onAdd: () {
        // TODO: Add vendor
      },
      itemBuilder: (vendor) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.local_shipping),
          title: Text(vendor['name'] ?? 'Unknown'),
          subtitle: Text('${vendor['contact'] ?? ''}\n${vendor['service'] ?? ''}'),
        ),
      ),
    );
  }
}

