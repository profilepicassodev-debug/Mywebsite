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
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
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


