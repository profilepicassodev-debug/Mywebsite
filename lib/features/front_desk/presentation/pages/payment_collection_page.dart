import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';

class PaymentCollectionPage extends StatefulWidget {
  const PaymentCollectionPage({super.key});

  @override
  State<PaymentCollectionPage> createState() => _PaymentCollectionPageState();
}

class _PaymentCollectionPageState extends State<PaymentCollectionPage> {
  final PaymentProvider _provider = PaymentProvider();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _memberName = TextEditingController();
  final TextEditingController _memberId = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _provider.addPayment(
      memberId: _memberId.text,
      memberName: _memberName.text,
      amount: double.tryParse(_amount.text) ?? 0,
      method: _method,
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment recorded')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Collection')),
      body: ListView(
        padding: const EdgeInsets.all(16.w),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(children: <Widget>[
              TextFormField(controller: _memberName, decoration: const InputDecoration(labelText: 'Member Name'), validator: (String? v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 12.h),
              TextFormField(controller: _memberId, decoration: const InputDecoration(labelText: 'Member ID'), validator: (String? v) => (v == null || v.isEmpty) ? 'Required' : null),
              const SizedBox(height: 12.h),
              TextFormField(controller: _amount, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number, validator: (String? v) => (v == null || double.tryParse(v) == null) ? 'Enter amount' : null),
              const SizedBox(height: 12.h),
              DropdownButtonFormField<PaymentMethod>(
                value: _method,
                decoration: const InputDecoration(labelText: 'Method'),
                items: PaymentMethod.values
                    .map((PaymentMethod m) => DropdownMenuItem<PaymentMethod>(value: m, child: Text(m.name.toUpperCase())))
                    .toList(),
                onChanged: (PaymentMethod? v) => setState(() => _method = v ?? PaymentMethod.cash),
              ),
              const SizedBox(height: 16.h),
              ElevatedButton(onPressed: _submit, child: const Text('Record Payment')),
            ]),
          ),
          const SizedBox(height: 24.h),
          const Divider(),
          const SizedBox(height: 12.h),
          const Text('Recent Payments'),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _provider.payments.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final PaymentRecord p = _provider.payments[i];
              return ListTile(
                title: Text('${p.memberName} • ₹${p.amount.toStringAsFixed(2)}'),
                subtitle: Text(p.method.name.toUpperCase()),
              );
            },
          )
        ],
      ),
    );
  }
}


