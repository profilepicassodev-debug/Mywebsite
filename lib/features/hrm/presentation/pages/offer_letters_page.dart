import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class OfferLettersPage extends StatelessWidget {
  const OfferLettersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchOfferLetters() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/hrm/offer_letters');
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
      title: 'Offer Letters',
      fetchData: _fetchOfferLetters,
      addButtonLabel: 'Create Offer Letter',
      onAdd: () {
        // TODO: Create offer letter
      },
      itemBuilder: (letter) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.mail),
          title: Text(letter['candidate_name'] ?? 'Unknown'),
          subtitle: Text('Position: ${letter['position'] ?? 'N/A'}\nDate: ${letter['date'] ?? 'N/A'}'),
          trailing: Chip(label: Text(letter['status'] ?? 'pending')),
        ),
      ),
    );
  }
}

