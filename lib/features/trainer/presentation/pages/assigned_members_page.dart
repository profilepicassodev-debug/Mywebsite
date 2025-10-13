import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
      appBar: AppBar(title: const Text('Trainer Assigned Members')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.w),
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


