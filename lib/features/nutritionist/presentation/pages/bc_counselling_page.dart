import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class BCCounsellingPage extends StatelessWidget {
  const BCCounsellingPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchBCSessions() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/nutritionist/bc_counselling');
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
      title: 'BC Counselling',
      fetchData: _fetchBCSessions,
      itemBuilder: (session) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.analytics),
          title: Text('Member: ${session['member_name'] ?? 'N/A'}'),
          subtitle: Text('Date: ${session['date'] ?? 'N/A'}\nBody Fat: ${session['body_fat'] ?? 'N/A'}%'),
          trailing: const Icon(Icons.arrow_forward),
        ),
      ),
    );
  }
}
