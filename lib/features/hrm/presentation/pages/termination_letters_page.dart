import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class TerminationLettersPage extends StatelessWidget {
  const TerminationLettersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchTerminationLetters() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/hrm/termination_letters');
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
      title: 'Termination Letters',
      fetchData: _fetchTerminationLetters,
      addButtonLabel: 'Create Letter',
      onAdd: () {
        // TODO: Create termination letter
      },
      itemBuilder: (letter) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.cancel, color: Colors.red),
          title: Text(letter['staff_name'] ?? 'Unknown'),
          subtitle: Text('Reason: ${letter['reason'] ?? 'N/A'}\nDate: ${letter['date'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

