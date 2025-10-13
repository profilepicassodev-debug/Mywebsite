import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NutritionistAssignedMembersPage extends StatelessWidget {
  const NutritionistAssignedMembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> list = <Map<String, String>>[
      <String, String>{'name': 'Zoya Khan', 'focus': 'Lean mass'},
      <String, String>{'name': 'Dev Patel', 'focus': 'Fat loss'},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Nutritionist Assigned Members')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.w),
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


