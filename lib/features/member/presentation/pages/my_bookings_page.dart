import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final List<Map<String, dynamic>> _bookings = <Map<String, dynamic>>[
    <String, dynamic>{'service': 'Massage', 'time': '2025-10-14 10:00', 'status': 'CONFIRMED'},
    <String, dynamic>{'service': 'Swimming', 'time': '2025-10-15 18:00', 'status': 'CONFIRMED'},
  ];

  void _cancel(int index) {
    setState(() => _bookings[index]['status'] = 'CANCELLED');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
        itemCount: _bookings.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, int i) {
          final Map<String, dynamic> b = _bookings[i];
          return ListTile(
            title: Text(b['service'] as String),
            subtitle: Text('${b['time']} • ${b['status']}'),
            trailing: TextButton(
              onPressed: (b['status'] == 'CANCELLED') ? null : () => _cancel(i),
              child: const Text('Cancel'),
            ),
          );
        },
      ),
    );
  }
}


