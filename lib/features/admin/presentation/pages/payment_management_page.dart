import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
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
    
    // Use the context only after confirming the widget is still mounted
    if (mounted) {
      await showDialog<void>(
        context: context,
        builder: (BuildContext builderContext) => AlertDialog(
          title: const Text('CSV Preview'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          content: SingleChildScrollView(child: Text(csv)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(builderContext),
              style: TextButton.styleFrom(foregroundColor: AppTheme.primaryBlue),
              child: const Text('Close')
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Payments Console',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: <Widget>[
          IconButton(
            onPressed: () => _exportCsv(context), 
            icon: Icon(Icons.download, color: AppTheme.pureBlack)
          ),
        ],
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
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
              style: TextButton.styleFrom(
                foregroundColor: p.refunded ? AppTheme.textSecondary : AppTheme.primaryBlue,
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const Divider(),
        itemCount: _provider.payments.length,
      ),
    );
  }
}


