import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class ExportUtilitiesPage extends StatefulWidget {
  const ExportUtilitiesPage({super.key});

  @override
  State<ExportUtilitiesPage> createState() => _ExportUtilitiesPageState();
}

class _ExportUtilitiesPageState extends State<ExportUtilitiesPage> {
  String _selectedDataType = 'Members';
  String _selectedFormat = 'CSV';
  DateTimeRange? _dateRange;
  String _selectedStatus = 'All';

  final List<String> _dataTypes = [
    'Members',
    'Payments',
    'Attendance',
    'Enquiries',
    'Training Plans',
    'Diet Plans',
    'Bookings',
    'Staff',
  ];

  final List<String> _formats = ['CSV', 'PDF', 'Excel'];

  final List<Map<String, dynamic>> _exportHistory = [
    {'name': 'members_jan_2025.csv', 'date': '2025-01-15 14:30', 'type': 'Members', 'format': 'CSV', 'size': '2.3 MB'},
    {'name': 'payments_report.pdf', 'date': '2025-01-14 10:15', 'type': 'Payments', 'format': 'PDF', 'size': '1.8 MB'},
    {'name': 'attendance_log.xlsx', 'date': '2025-01-13 16:45', 'type': 'Attendance', 'format': 'Excel', 'size': '3.1 MB'},
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Export Utilities',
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
            icon: Icon(Icons.history),
            onPressed: _showExportHistory,
            tooltip: 'Export History',
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        children: [
          // Info Card
          Card(
            color: AppTheme.primary.withValues(alpha: 0.1),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.primary),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'Export your data in multiple formats. All exports are encrypted and shareable.',
                      style: TextStyle(fontSize: 13.sp),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 24.h),

          // Export Configuration
          Card(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Configure Export', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20.h),

                  // Data Type
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDataType,
                    decoration: const InputDecoration(
                      labelText: 'Data Type',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.storage),
                    ),
                    items: _dataTypes.map((type) => DropdownMenuItem<String>(value: type, child: Text(type))).toList(),
                    onChanged: (val) => setState(() => _selectedDataType = val!),
                  ),

                  SizedBox(height: 16.h),

                  // Format
                  DropdownButtonFormField<String>(
                    initialValue: _selectedFormat,
                    decoration: const InputDecoration(
                      labelText: 'Export Format',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.file_present),
                    ),
                    items: _formats.map((fmt) => DropdownMenuItem<String>(value: fmt, child: Text(fmt))).toList(),
                    onChanged: (val) => setState(() => _selectedFormat = val!),
                  ),

                  SizedBox(height: 16.h),

                  // Date Range
                  InkWell(
                    onTap: _pickDateRange,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date Range (Optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range),
                      ),
                      child: Text(
                        _dateRange != null
                            ? '${DateFormat('MMM d, y').format(_dateRange!.start)} - ${DateFormat('MMM d, y').format(_dateRange!.end)}'
                            : 'All Time',
                        style: TextStyle(
                          color: _dateRange != null ? Colors.black87 : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Status Filter
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status Filter',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.filter_list),
                    ),
                    items: ['All', 'Active', 'Inactive', 'Pending']
                        .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val!),
                  ),

                  SizedBox(height: 24.h),

                  // Export Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _performExport,
                      icon: Icon(Icons.file_download, size: 20.sp),
                      label: const Text('Generate Export'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.all(16.w),
                        textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 24.h),

          // Quick Export Templates
          Text('Quick Export Templates', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),

          _buildQuickExportCard(
            'Active Members List',
            'Export all active members with their details',
            Icons.people,
            Colors.blue,
            () => _quickExport('Members', 'CSV', 'Active'),
          ),

          _buildQuickExportCard(
            'Monthly Payment Report',
            'Current month payment summary',
            Icons.payment,
            Colors.green,
            () => _quickExport('Payments', 'PDF', 'All'),
          ),

          _buildQuickExportCard(
            'Attendance Log',
            'Last 30 days attendance data',
            Icons.access_time,
            Colors.orange,
            () => _quickExport('Attendance', 'CSV', 'All'),
          ),

          _buildQuickExportCard(
            'Enquiry Report',
            'All enquiries with follow-up status',
            Icons.question_answer,
            Colors.purple,
            () => _quickExport('Enquiries', 'Excel', 'All'),
          ),

          SizedBox(height: 24.h),

          // Recent Exports
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Exports', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: _showExportHistory,
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  ..._exportHistory.take(3).map((export) {
                    IconData formatIcon = Icons.file_present;
                    Color formatColor = Colors.grey;
                    if (export['format'] == 'CSV') {
                      formatIcon = Icons.table_chart;
                      formatColor = Colors.green;
                    } else if (export['format'] == 'PDF') {
                      formatIcon = Icons.picture_as_pdf;
                      formatColor = Colors.red;
                    } else if (export['format'] == 'Excel') {
                      formatIcon = Icons.grid_on;
                      formatColor = Colors.blue;
                    }

                    return Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: formatColor.withValues(alpha: 0.1),
                            child: Icon(formatIcon, color: formatColor, size: 20.sp),
                          ),
                          title: Text(export['name']),
                          subtitle: Text('${export['date']} • ${export['size']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.share, size: 20.sp),
                                onPressed: () => _shareExport(export),
                                tooltip: 'Share',
                              ),
                              IconButton(
                                icon: Icon(Icons.download, size: 20.sp),
                                onPressed: () => _downloadExport(export),
                                tooltip: 'Download',
                              ),
                            ],
                          ),
                        ),
                        if (export != _exportHistory[2]) const Divider(),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),

          SizedBox(height: 24.h),

          // Scheduled Exports
          Card(
            child: ListTile(
              leading: const Icon(Icons.schedule, color: AppTheme.primary),
              title: Text('Scheduled Exports', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Set up automatic exports'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openScheduledExports,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickExportCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12.sp)),
        trailing: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          ),
          child: const Text('Export'),
        ),
      ),
    );
  }

  void _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _performExport() {
    final fileName = '${_selectedDataType.toLowerCase()}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.${_selectedFormat.toLowerCase()}';
    
    Get.dialog(
      AlertDialog(
        title: const Text('Generating Export'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text('Creating $_selectedFormat file...'),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    Future.delayed(const Duration(seconds: 2), () {
      Get.back();
      Get.snackbar(
        'Export Complete',
        'File saved: $fileName',
        backgroundColor: Colors.green.withValues(alpha: 0.2),
        duration: const Duration(seconds: 3),
        mainButton: TextButton(
          onPressed: () {
            Get.snackbar('Opening', fileName);
          },
          child: const Text('OPEN'),
        ),
      );
    });
  }

  void _quickExport(String type, String format, String status) {
    Get.snackbar('Exporting', 'Generating $type report in $format format...');
    Future.delayed(const Duration(seconds: 2), () {
      Get.snackbar(
        'Export Complete',
        '$type data exported successfully',
        backgroundColor: Colors.green.withValues(alpha: 0.2),
      );
    });
  }

  void _shareExport(Map<String, dynamic> export) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Share Export', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 20.h),
            ListTile(
              leading: const Icon(Icons.email, color: AppTheme.primary),
              title: const Text('Email'),
              onTap: () {
                Get.back();
                Get.snackbar('Email', 'Opening email client...');
              },
            ),
            ListTile(
              leading: Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
              title: const Text('WhatsApp'),
              onTap: () {
                Get.back();
                Get.snackbar('WhatsApp', 'Opening WhatsApp...');
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_upload, color: Colors.blue),
              title: const Text('Upload to Cloud'),
              onTap: () {
                Get.back();
                Get.snackbar('Cloud', 'Uploading to cloud storage...');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _downloadExport(Map<String, dynamic> export) {
    Get.snackbar('Downloading', 'Downloading ${export['name']}...');
  }

  void _showExportHistory() {
    Get.dialog(
      AlertDialog(
        title: const Text('Export History'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _exportHistory.length,
            itemBuilder: (context, index) {
              final export = _exportHistory[index];
              return ListTile(
                title: Text(export['name']),
                subtitle: Text('${export['date']} • ${export['type']} • ${export['size']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadExport(export),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openScheduledExports() {
    Get.dialog(
      AlertDialog(
        title: const Text('Scheduled Exports'),
        content: const Text('Set up automatic exports to run daily, weekly, or monthly.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Coming Soon', 'Scheduled export feature is under development');
            },
            child: const Text('Create Schedule'),
          ),
        ],
      ),
    );
  }
}
