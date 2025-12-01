import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class NutritionistAssignedMembersPage extends StatelessWidget {
  const NutritionistAssignedMembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> list = <Map<String, String>>[
      <String, String>{'name': 'Zoya Khan', 'focus': 'Lean mass'},
      <String, String>{'name': 'Dev Patel', 'focus': 'Fat loss'},
    ];
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Nutritionist Assigned Members',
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
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        itemCount: list.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, String> m = list[i];
          return ListTile(
            leading: CircleAvatar(child: Text(m['name']![0])),
            title: Text(m['name']!),
            subtitle: Text(m['focus']!),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}


