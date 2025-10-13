import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';
class PaymentManagementPage extends StatefulWidget {
  const PaymentManagementPage({super.key});

  @override
  State<PaymentManagementPage> createState() => _PaymentManagementPageState();
}

class _PaymentManagementPageState extends State<PaymentManagementPage> {
  final PaymentProvider _provider = PaymentProvider();

  Future<void> _exportCsv(BuildContext context) async {
    final String csv = await _provider.exportCsv();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('CSV Preview'),
        content: SingleChildScrollView(child: Text(csv)),
        actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments Console'),
        actions: <Widget>[
          IconButton(onPressed: () => _exportCsv(context), icon: const Icon(Icons.download)),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.w),
        itemBuilder: (BuildContext _, int i) {
          final PaymentRecord p = _provider.payments[i];
          return ListTile(
            leading: CircleAvatar(child: Text(p.memberName.isNotEmpty ? p.memberName[0] : '?')),
            title: Text('${p.memberName} • ₹${p.amount.toStringAsFixed(2)}'),
            subtitle: Text('${p.method.name.toUpperCase()} • ${p.date.toLocal()}'),
            trailing: TextButton.icon(
              onPressed: p.refunded ? null : () => setState(() => _provider.refund(p.id)),
              icon: const Icon(Icons.undo),
              label: Text(p.refunded ? 'Refunded' : 'Refund'),
            ),
          );
        },
        separatorBuilder: (_, __) => const Divider(),
        itemCount: _provider.payments.length,
      ),
    );
  }
}


