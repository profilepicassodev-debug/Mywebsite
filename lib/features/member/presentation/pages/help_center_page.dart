import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
        children: const <Widget>[
          ListTile(title: Text('FAQ'), subtitle: Text('How to reset password?')), 
          Divider(),
          ListTile(title: Text('Contact'), subtitle: Text('support@thexlgym.com')), 
          Divider(),
          ListTile(title: Text('Tickets'), subtitle: Text('Open support ticket (external link)')),
        ],
      ),
    );
  }
}


