import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class FrontDeskClassesPage extends StatelessWidget {
  const FrontDeskClassesPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchClasses() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/classes');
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
      title: 'Classes',
      fetchData: _fetchClasses,
      itemBuilder: (classItem) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.fitness_center),
          title: Text(classItem['name'] ?? 'Unknown'),
          subtitle: Text('Instructor: ${classItem['instructor'] ?? 'N/A'}\nTime: ${classItem['time'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

