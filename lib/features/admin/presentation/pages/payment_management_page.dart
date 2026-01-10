import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/payment_provider.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';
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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Aesthetic Header - Full Width (Member Design System Style)
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.payment_rounded,
                        color: NeonTheme.neonGreen,
                        size: 28.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'PAYMENTS CONSOLE',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'View all payment records',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _exportCsv(context),
                      icon: Icon(Icons.download_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                    ),
                  ],
                ),
              ),
            ),
            // Payments List
            _provider.payments.isEmpty
                ? SliverFillRemaining(
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(40.w),
                        child: PremiumCard(
                          padding: EdgeInsets.all(40.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonGreen,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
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
                        ),
                      ),
                    ),
                  )
                : SliverList.separated(
                    itemCount: _provider.payments.length,
                    separatorBuilder: (context, index) => SizedBox(height: 12.h),
                    itemBuilder: (BuildContext _, int i) {
                      final PaymentRecord p = _provider.payments[i];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 0),
                        child: PremiumCard(
                          accentColor: p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen,
                          padding: EdgeInsets.all(20.w),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: NeonTheme.iconContainer(
                                  p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen,
                                ),
                                child: Icon(
                                  Icons.payment_rounded,
                                  color: p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen,
                                  size: 20.sp,
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '₹${p.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      p.memberName,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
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
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: (p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  p.refunded ? 'REFUNDED' : 'PAID',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    color: p.refunded ? NeonTheme.neonRed : NeonTheme.neonGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
