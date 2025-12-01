import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class _TrainerMemberItem {
  _TrainerMemberItem(this.id, this.name, this.goal);
  final String id;
  final String name;
  final String goal;
}

class TrainerAssignedMembersPage extends StatelessWidget {
  const TrainerAssignedMembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_TrainerMemberItem> list = <_TrainerMemberItem>[
      _TrainerMemberItem('m1', 'Riya Sharma', 'Fat loss'),
      _TrainerMemberItem('m2', 'Arjun Mehta', 'Strength'),
    ];
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Trainer Assigned Members',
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
          final _TrainerMemberItem m = list[i];
          return ListTile(
            leading: CircleAvatar(child: Text(m.name[0])),
            title: Text(m.name),
            subtitle: Text(m.goal),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}


