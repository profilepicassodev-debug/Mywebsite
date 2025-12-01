import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class CafeReportsPage extends StatelessWidget {
  const CafeReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[
      <String, dynamic>{'date': '2025-10-12', 'served': 35, 'pending': 5},
      <String, dynamic>{'date': '2025-10-13', 'served': 42, 'pending': 2},
    ];
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Cafe Reports',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: <Widget>[
          IconButton(
            onPressed: () {}, 
            icon: Icon(Icons.download, color: AppTheme.pureBlack)
          )
        ],
      ),
      body: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: rows.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, dynamic> r = rows[i];
          return ListTile(
            title: Text(r['date'] as String),
            subtitle: Text('Served: ${r['served']} • Pending: ${r['pending']}'),
          );
        },
      ),
    );
  }
}


