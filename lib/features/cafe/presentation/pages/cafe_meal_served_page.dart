import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CafeMealServedPage extends StatefulWidget {
  const CafeMealServedPage({super.key});

  @override
  State<CafeMealServedPage> createState() => _CafeMealServedPageState();
}

class _CafeMealServedPageState extends State<CafeMealServedPage> {
  final List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[
    <String, dynamic>{'member': 'Riya Sharma', 'meal': 'Keto Lunch', 'served': false},
    <String, dynamic>{'member': 'Dev Patel', 'meal': 'High Protein Snack', 'served': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Meals Served')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.w),
        itemCount: _rows.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, dynamic> r = _rows[i];
          return SwitchListTile(
            title: Text(r['member'] as String),
            subtitle: Text(r['meal'] as String),
            value: r['served'] as bool,
            onChanged: (bool v) => setState(() => _rows[i]['served'] = v),
          );
        },
      ),
    );
  }
}


