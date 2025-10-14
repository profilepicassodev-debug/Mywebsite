import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class MemberMedicalViewPage extends StatelessWidget {
  const MemberMedicalViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Medical Details'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: const <Widget>[
          ListTile(title: Text('Allergies'), subtitle: Text('Peanuts, Lactose')),
          Divider(),
          ListTile(title: Text('Injuries'), subtitle: Text('Knee ACL (2019), Shoulder impingement')),
          Divider(),
          ListTile(title: Text('Notes'), subtitle: Text('Avoid deep squats; prefer leg press.')),
        ],
      ),
    );
  }
}


