import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class AccountantAppointmentLettersPage extends StatelessWidget {
  const AccountantAppointmentLettersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchLetters() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/accountant/appointments');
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
      title: 'Appointment Letters',
      fetchData: _fetchLetters,
      itemBuilder: (letter) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.assignment),
          title: Text(letter['staff_name'] ?? 'Unknown'),
          subtitle: Text('Position: ${letter['position'] ?? 'N/A'}\nDate: ${letter['date'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

