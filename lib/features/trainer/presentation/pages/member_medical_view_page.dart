import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MemberMedicalViewPage extends StatelessWidget {
  const MemberMedicalViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Member Medical Details',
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


