import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class TrainersPage extends StatelessWidget {
  const TrainersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchTrainers() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/staff', queryParams: {'role': 'trainer'});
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
      title: 'Trainers',
      fetchData: _fetchTrainers,
      itemBuilder: (trainer) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(trainer['name'] ?? 'Unknown'),
          subtitle: Text('${trainer['email'] ?? ''}\n${trainer['phone'] ?? ''}'),
          trailing: Chip(
            label: Text(trainer['status'] ?? 'active'),
          ),
        ),
      ),
    );
  }
}

