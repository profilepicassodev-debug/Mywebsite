import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class BillingInvoicesPage extends StatelessWidget {
  const BillingInvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> invoices = <Map<String, dynamic>>[
      <String, dynamic>{'id': 'INV-1001', 'amount': 1999.0, 'date': '2025-09-30'},
      <String, dynamic>{'id': 'INV-1002', 'amount': 2999.0, 'date': '2025-10-10'},
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing & Invoices'),
        centerTitle: true, // Added for consistency
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        itemCount: invoices.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, dynamic> inv = invoices[i];
          return ListTile(
            title: Text(inv['id'] as String),
            subtitle: Text('${inv['date']} • ₹${(inv['amount'] as double).toStringAsFixed(2)}'),
            trailing: Wrap(spacing: 8, children: <Widget>[
              IconButton(onPressed: () {}, icon: const Icon(Icons.download)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.share)),
            ]),
          );
        },
      ),
    );
  }
}


