import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class PTTrialPage extends StatelessWidget {
  const PTTrialPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchTrials() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/pt_manager/pt_trials');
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
      title: 'PT Trials',
      fetchData: _fetchTrials,
      itemBuilder: (trial) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.play_circle),
          title: Text('Member: ${trial['member_name'] ?? 'N/A'}'),
          subtitle: Text('Trainer: ${trial['trainer_name'] ?? 'N/A'}\nStatus: ${trial['status'] ?? 'active'}'),
          trailing: trial['status'] == 'active'
              ? ElevatedButton(
                  onPressed: () {
                    // TODO: Continue trial
                  },
                  child: const Text('Continue'),
                )
              : null,
        ),
      ),
    );
  }
}

