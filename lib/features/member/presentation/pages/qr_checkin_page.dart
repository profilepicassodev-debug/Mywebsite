import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QrCheckinPage extends StatelessWidget {
  const QrCheckinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Check-in')),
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
            const SizedBox(height: 12.h),
            const Text('Member ID: TXL-001234'),
          ],
        ),
      ),
    );
  }
}


