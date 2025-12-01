import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class QrCheckinPage extends StatelessWidget {
  const QrCheckinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Digital Check-in',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 180.w,
              height: 180.h,
              color: Colors.black12,
              alignment: Alignment.center,
              child: const Text('QR CODE'),
            ),
            SizedBox(height: 12.h),
            const Text('Member ID: TXL-001234'),
          ],
        ),
      ),
    );
  }
}


