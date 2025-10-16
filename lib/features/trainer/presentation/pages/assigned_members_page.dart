import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trainer Assigned Members'),
        centerTitle: true, // Added for consistency
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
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


