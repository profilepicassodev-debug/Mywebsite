import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class NutritionistAppointmentsPage extends StatelessWidget {
  const NutritionistAppointmentsPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchAppointments() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/nutritionist/appointments');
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
      title: 'Appointments',
      fetchData: _fetchAppointments,
      itemBuilder: (appointment) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text('Member: ${appointment['member_name'] ?? 'N/A'}'),
          subtitle: Text('Date: ${appointment['date'] ?? 'N/A'}\nTime: ${appointment['time'] ?? 'N/A'}'),
          trailing: Chip(label: Text(appointment['status'] ?? 'scheduled')),
        ),
      ),
    );
  }
}

