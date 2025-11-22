import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/generic_list_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({Key? key}) : super(key: key);

  Future<List<Map<String, dynamic>>> _fetchOrders() async {
    try {
      final apiService = ApiService();
      final response = await apiService.get('/cafe/orders');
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
      title: 'Orders',
      fetchData: _fetchOrders,
      itemBuilder: (order) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: ListTile(
          leading: const Icon(Icons.shopping_cart),
          title: Text('Order #${order['id'] ?? 'N/A'}'),
          subtitle: Text('Member: ${order['member_name'] ?? 'N/A'}\nTotal: ₹${order['total'] ?? '0'}'),
          trailing: Chip(label: Text(order['status'] ?? 'pending')),
        ),
      ),
    );
  }
}

