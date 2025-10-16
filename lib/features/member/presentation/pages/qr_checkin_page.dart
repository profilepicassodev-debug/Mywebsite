import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class QrCheckinPage extends StatelessWidget {
  const QrCheckinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Check-in'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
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


