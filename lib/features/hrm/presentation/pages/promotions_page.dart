import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class PromotionsPage extends StatelessWidget {
  const PromotionsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchPromotions() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/hrm/promotions');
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
      title: 'Promotions',
      fetchData: _fetchPromotions,
      addButtonLabel: 'Create Promotion',
      onAdd: () {
        // TODO: Create promotion
      },
      itemBuilder: (promotion) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.trending_up),
          title: Text(promotion['staff_name'] ?? 'Unknown'),
          subtitle: Text('From: ${promotion['from_position'] ?? 'N/A'}\nTo: ${promotion['to_position'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

