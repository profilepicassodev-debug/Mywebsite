import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class AccountantStaffAttendancePage extends StatelessWidget {
  const AccountantStaffAttendancePage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchAttendance() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/accountant/staff_attendance');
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
      title: 'Staff Attendance',
      fetchData: _fetchAttendance,
      itemBuilder: (attendance) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.person),
          title: Text(attendance['staff_name'] ?? 'Unknown'),
          subtitle: Text('Date: ${attendance['date'] ?? 'N/A'}\nStatus: ${attendance['status'] ?? 'N/A'}'),
        ),
      ),
    );
  }
}

