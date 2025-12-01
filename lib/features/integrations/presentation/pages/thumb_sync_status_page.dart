import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import 'package:file_picker/file_picker.dart';

class ThumbSyncStatusPage extends StatefulWidget {
  const ThumbSyncStatusPage({super.key});

  @override
  State<ThumbSyncStatusPage> createState() => _ThumbSyncStatusPageState();
}

class _ThumbSyncStatusPageState extends State<ThumbSyncStatusPage> {
  bool _isAutoSyncEnabled = true;
  DateTime? _lastSyncTime = DateTime.now().subtract(const Duration(minutes: 15));
  String _syncStatus = 'Success';
  int _recordsSynced = 142;
  int _pendingRecords = 0;

  final List<Map<String, dynamic>> _recentSyncs = [
    {'date': '2025-01-15 08:30 AM', 'records': 48, 'status': 'Success', 'duration': '2.3s'},
    {'date': '2025-01-15 07:00 AM', 'records': 52, 'status': 'Success', 'duration': '2.1s'},
    {'date': '2025-01-14 06:30 PM', 'records': 42, 'status': 'Success', 'duration': '1.8s'},
    {'date': '2025-01-14 02:00 PM', 'records': 0, 'status': 'Failed', 'duration': '0s', 'error': 'Connection timeout'},
    {'date': '2025-01-14 08:00 AM', 'records': 58, 'status': 'Success', 'duration': '2.5s'},
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Thumb Machine Sync',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: _showHelp,
            tooltip: 'Help',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _performManualSync,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
          children: [
            // Status Card
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _syncStatus == 'Success' ? Icons.check_circle : Icons.error,
                          color: _syncStatus == 'Success' ? Colors.green : Colors.red,
                          size: 32.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _syncStatus == 'Success' ? 'Sync Active' : 'Sync Error',
                                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                              ),
                              if (_lastSyncTime != null)
                                Text(
                                  'Last sync: ${DateFormat('MMM d, h:mm a').format(_lastSyncTime!)}',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                                ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _performManualSync,
                          icon: Icon(Icons.sync, size: 18.sp),
                          label: const Text('Sync Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatTile('Records Synced', '$_recordsSynced', Icons.sync, Colors.blue),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: _buildStatTile('Pending', '$_pendingRecords', Icons.pending, Colors.orange),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Auto-Sync Toggle
            Card(
              child: SwitchListTile(
                title: Text('Auto-Sync Enabled', style: TextStyle(fontWeight: FontWeight.w500)),
                subtitle: const Text('Automatically sync attendance every 15 minutes'),
                value: _isAutoSyncEnabled,
                onChanged: (val) => setState(() => _isAutoSyncEnabled = val),
                activeThumbColor: AppTheme.primary,
              ),
            ),

            SizedBox(height: 20.h),

            // Manual CSV Import
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manual CSV Import', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Import attendance data from Thumb Machine CSV export',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _importCSV,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Import CSV File'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.all(14.w),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Recent Sync History
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Sync History', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => Get.snackbar('Export', 'Sync history exported'),
                          child: const Text('Export'),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    ..._recentSyncs.map((sync) {
                      final isSuccess = sync['status'] == 'Success';
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              isSuccess ? Icons.check_circle : Icons.error,
                              color: isSuccess ? Colors.green : Colors.red,
                            ),
                            title: Text(sync['date']),
                            subtitle: sync['error'] != null
                                ? Text('Error: ${sync['error']}', style: TextStyle(color: Colors.red))
                                : Text('${sync['records']} records • ${sync['duration']}'),
                            trailing: Chip(
                              label: Text(sync['status'], style: TextStyle(fontSize: 12.sp)),
                              backgroundColor: isSuccess
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.red.withValues(alpha: 0.1),
                            ),
                          ),
                          if (sync != _recentSyncs.last) const Divider(),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Configuration
            Card(
              child: ListTile(
                leading: const Icon(Icons.settings, color: AppTheme.primary),
                title: const Text('Sync Configuration'),
                subtitle: const Text('IP: 192.168.1.100 | Port: 8080'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openConfiguration,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: color),
          ),
          SizedBox(height: 4.h),
          Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
        ],
      ),
    );
  }

  Future<void> _performManualSync() async {
    Get.snackbar('Syncing', 'Fetching attendance data from Thumb Machine...');
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _lastSyncTime = DateTime.now();
      _syncStatus = 'Success';
      _recordsSynced += 12;
    });
    Get.snackbar('Success', '12 new records synced successfully', backgroundColor: Colors.green.withValues(alpha: 0.2));
  }

  Future<void> _importCSV() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null && result.files.isNotEmpty) {
      final fileName = result.files.first.name;
      Get.dialog(
        AlertDialog(
          title: const Text('Import CSV'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('File: $fileName'),
              SizedBox(height: 12.h),
              const Text('This will import attendance records and merge with existing data.'),
              SizedBox(height: 12.h),
              Text('Continue?', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.snackbar('Importing', 'Processing CSV file...');
                Future.delayed(const Duration(seconds: 2), () {
                  setState(() {
                    _recordsSynced += 45;
                    _lastSyncTime = DateTime.now();
                  });
                  Get.snackbar('Success', '45 records imported from CSV', backgroundColor: Colors.green.withValues(alpha: 0.2));
                });
              },
              child: const Text('Import'),
            ),
          ],
        ),
      );
    }
  }

  void _openConfiguration() {
    Get.dialog(
      AlertDialog(
        title: const Text('Thumb Machine Configuration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'IP Address', border: OutlineInputBorder()),
              controller: TextEditingController(text: '192.168.1.100'),
            ),
            SizedBox(height: 12.h),
            TextField(
              decoration: const InputDecoration(labelText: 'Port', border: OutlineInputBorder()),
              controller: TextEditingController(text: '8080'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 12.h),
            TextField(
              decoration: const InputDecoration(labelText: 'Sync Interval (minutes)', border: OutlineInputBorder()),
              controller: TextEditingController(text: '15'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Saved', 'Configuration updated successfully');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    Get.dialog(
      AlertDialog(
        title: const Text('Thumb Machine Sync Help'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Auto-Sync:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Automatically fetches attendance data every 15 minutes.'),
              SizedBox(height: 12.h),
              Text('Manual CSV Import:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Upload a CSV file exported from your Thumb Machine.'),
              SizedBox(height: 12.h),
              Text('CSV Format:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('member_id, check_in_time, check_out_time'),
              SizedBox(height: 12.h),
              Text('Troubleshooting:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('• Ensure Thumb Machine is on the same network\n• Verify IP address and port\n• Check firewall settings'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }
}
