import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Help & Support',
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


