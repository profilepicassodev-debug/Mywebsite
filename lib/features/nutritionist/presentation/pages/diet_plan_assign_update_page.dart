import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class DietPlanAssignUpdatePage extends StatefulWidget {
  const DietPlanAssignUpdatePage({super.key});

  @override
  State<DietPlanAssignUpdatePage> createState() => _DietPlanAssignUpdatePageState();
}

class _DietPlanAssignUpdatePageState extends State<DietPlanAssignUpdatePage> {
  final List<String> _members = <String>['Riya Sharma', 'Arjun Mehta', 'Zoya Khan'];
  String? _selectedMember;
  final List<String> _versions = <String>['v1 - 2025-01-10', 'v2 - 2025-02-12'];
  String? _selectedVersion;

  void _assign() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan assigned/updated')));
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Assign/Update Diet Plan',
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
      body: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const Text('Member'),
          DropdownButton<String>(
            value: _selectedMember,
            hint: const Text('Select member'),
            isExpanded: true,
            items: _members.map((String m) => DropdownMenuItem<String>(value: m, child: Text(m))).toList(),
            onChanged: (String? v) => setState(() => _selectedMember = v),
          ),
          SizedBox(height: 16.h),
          const Text('Plan Version'),
          DropdownButton<String>(
            value: _selectedVersion,
            hint: const Text('Select version'),
            isExpanded: true,
            items: _versions.map((String v) => DropdownMenuItem<String>(value: v, child: Text(v))).toList(),
            onChanged: (String? v) => setState(() => _selectedVersion = v),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(onPressed: _assign, child: const Text('Assign/Update')),
        ]),
      ),
    );
  }
}


