import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class MassagePage extends StatelessWidget {
  const MassagePage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchTherapists() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/pt_manager/massage_therapists');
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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Massage Management'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Therapists'),
              Tab(text: 'Appointments'),
              Tab(text: 'Feedback'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            GenericListPage<Map<String, dynamic>>(
              title: '',
              fetchData: _fetchTherapists,
              showSearch: false,
              itemBuilder: (therapist) => Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: const Icon(Icons.spa),
                  title: Text(therapist['name'] ?? 'Unknown'),
                  subtitle: Text('${therapist['specialization'] ?? ''}\nRating: ${therapist['rating'] ?? 'N/A'}'),
                ),
              ),
            ),
            const Center(child: Text('Appointments Tab')),
            const Center(child: Text('Feedback Tab')),
          ],
        ),
      ),
    );
  }
}

