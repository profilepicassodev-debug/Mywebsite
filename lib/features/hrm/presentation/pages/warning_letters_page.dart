import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class WarningLettersPage extends StatelessWidget {
  const WarningLettersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchWarningLetters() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/hrm/warning_letters');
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
      title: 'Warning Letters',
      fetchData: _fetchWarningLetters,
      addButtonLabel: 'Create Warning Letter',
      onAdd: () {
        // TODO: Create warning letter
      },
      itemBuilder: (letter) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.warning, color: Colors.orange),
          title: Text(letter['staff_name'] ?? 'Unknown'),
          subtitle: Text('Reason: ${letter['reason'] ?? 'N/A'}\nDate: ${letter['date'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

