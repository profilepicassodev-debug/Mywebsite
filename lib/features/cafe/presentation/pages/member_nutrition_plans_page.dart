import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MemberNutritionPlansPage extends StatelessWidget {
  const MemberNutritionPlansPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchPlans() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/cafe/member_nutrition_plans');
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
      title: 'Member Nutrition Plans',
      fetchData: _fetchPlans,
      itemBuilder: (plan) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.restaurant_menu),
          title: Text('Member: ${plan['member_name'] ?? 'N/A'}'),
          subtitle: Text('Plan: ${plan['plan_name'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

