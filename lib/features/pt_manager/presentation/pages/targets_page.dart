import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class PTTargetsPage extends StatelessWidget {
  const PTTargetsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchTargets() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/pt_manager/pt_targets');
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
      title: 'PT Targets',
      fetchData: _fetchTargets,
      addButtonLabel: 'Add Target',
      onAdd: () {
        // TODO: Navigate to add target
      },
      itemBuilder: (target) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.track_changes),
          title: Text('Trainer: ${target['trainer_name'] ?? 'N/A'}'),
          subtitle: Text('Target: ${target['target'] ?? 'N/A'}\nProgress: ${target['progress'] ?? '0'}%'),
          trailing: CircularProgressIndicator(
            value: (target['progress'] ?? 0) / 100,
          ),
        ),
      ),
    );
  }
}

