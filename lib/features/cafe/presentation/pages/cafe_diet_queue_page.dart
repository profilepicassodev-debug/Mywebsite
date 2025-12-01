import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class CafeDietQueuePage extends StatelessWidget {
  const CafeDietQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> queue = <Map<String, String>>[
      <String, String>{'member': 'Riya Sharma', 'meal': 'Keto Lunch'},
      <String, String>{'member': 'Dev Patel', 'meal': 'High Protein Snack'},
    ];
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Cafe Diet Queue',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: queue.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, String> it = queue[i];
          return ListTile(
            title: Text(it['member']!),
            subtitle: Text(it['meal']!),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}


