import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';
import '../../../../core/theme/neon_theme.dart';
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
              style: TextButton.styleFrom(foregroundColor: NeonTheme.neonBlue),
              child: const Text('Close')
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'PAYMENTS CONSOLE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            onPressed: () => _exportCsv(context),
            icon: Icon(Icons.download_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
        ],
      ),
      body: _provider.payments.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                  SizedBox(height: 20.h),
                  Text(
                    'No payments found',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.all(20.w),
              itemBuilder: (BuildContext _, int i) {
                final PaymentRecord p = _provider.payments[i];
                return Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: (p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Center(
                          child: Text(
                            p.memberName.isNotEmpty ? p.memberName[0].toUpperCase() : '?',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: NeonTheme.neonGreen,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₹${p.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w900,
                                color: NeonTheme.neonGreen,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              p.memberName,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${p.method.name.toUpperCase()} • ${p.date.toLocal()}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (p.refunded)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonRed.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(100.r),
                            border: Border.all(color: NeonTheme.neonRed.withOpacity(0.4), width: 1),
                          ),
                          child: Text(
                            'REFUNDED',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w800,
                              color: NeonTheme.neonRed,
                              letterSpacing: 1.0,
                            ),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () => setState(() => _provider.refund(p.id)),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonYellow,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.undo_rounded, color: Colors.black, size: 16.sp),
                                SizedBox(width: 4.w),
                                Text(
                                  'REFUND',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemCount: _provider.payments.length,
            ),
    );
  }
}


