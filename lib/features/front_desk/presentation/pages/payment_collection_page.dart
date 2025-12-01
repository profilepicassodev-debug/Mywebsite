import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Payment Collection',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(children: <Widget>[
              TextFormField(controller: _memberName, decoration: const InputDecoration(labelText: 'Member Name'), validator: (String? v) => (v == null || v.isEmpty) ? 'Required' : null),
              SizedBox(height: 12.h),
              TextFormField(controller: _memberId, decoration: const InputDecoration(labelText: 'Member ID'), validator: (String? v) => (v == null || v.isEmpty) ? 'Required' : null),
              SizedBox(height: 12.h),
              TextFormField(controller: _amount, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number, validator: (String? v) => (v == null || double.tryParse(v) == null) ? 'Enter amount' : null),
              SizedBox(height: 12.h),
              DropdownButtonFormField<PaymentMethod>(
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Method'),
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
                items: PaymentMethod.values
                    .map((PaymentMethod m) => DropdownMenuItem<PaymentMethod>(value: m, child: Text(m.name.toUpperCase())))
                    .toList(),
                onChanged: (PaymentMethod? v) => setState(() => _method = v ?? PaymentMethod.cash),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.pureWhite,
                ),
                child: const Text('Record Payment'),
              ),
            ]),
          ),
          SizedBox(height: 24.h),
          const Divider(height: 1),
          SizedBox(height: 12.h),
          Text('Recent Payments', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _provider.payments.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final PaymentRecord p = _provider.payments[i];
              return ListTile(
                title: Text('${p.memberName} • ₹${p.amount.toStringAsFixed(2)}', style: AppTheme.bodyLarge),
                subtitle: Text(p.method.name.toUpperCase(), style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary)),
                trailing: Icon(Icons.payments_rounded, color: AppTheme.primaryBlue, size: 18.sp),
              );
            },
          )
        ],
      ),
    );
  }
}


