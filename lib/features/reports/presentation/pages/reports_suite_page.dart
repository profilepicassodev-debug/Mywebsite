import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';

class ReportsSuitePage extends StatefulWidget {
  const ReportsSuitePage({super.key});

  @override
  State<ReportsSuitePage> createState() => _ReportsSuitePageState();
}

class _ReportsSuitePageState extends State<ReportsSuitePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTimeRange? _dateRange;
  String _selectedStatus = 'All';
  String _selectedPlan = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Default to current month
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Admin Reports Suite'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportCurrentReport,
            tooltip: 'Export Current Report',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.card_membership), text: 'Membership'),
            Tab(icon: Icon(Icons.account_balance_wallet), text: 'Accounts'),
            Tab(icon: Icon(Icons.question_answer), text: 'Enquiry'),
            Tab(icon: Icon(Icons.access_time), text: 'Attendance'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMembershipReport(),
                _buildAccountsReport(),
                _buildEnquiryReport(),
                _buildAttendanceReport(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickDateRange,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18.sp),
                        SizedBox(width: 8.w),
                        Text(
                          _dateRange != null
                              ? '${DateFormat('MMM d').format(_dateRange!.start)} - ${DateFormat('MMM d, y').format(_dateRange!.end)}'
                              : 'Select Date Range',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              ElevatedButton.icon(
                onPressed: _applyFilters,
                icon: Icon(Icons.filter_list, size: 18.sp),
                label: const Text('Apply'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          if (_tabController.index == 0 || _tabController.index == 3) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    items: ['All', 'Active', 'Inactive', 'Frozen', 'Expired']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val!),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPlan,
                    decoration: InputDecoration(
                      labelText: 'Plan',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    items: ['All', 'Monthly', 'Quarterly', 'Yearly', 'PT']
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedPlan = val!),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMembershipReport() {
    final mockData = [
      {'name': 'John Doe', 'plan': 'Monthly', 'status': 'Active', 'joined': '2025-01-10', 'expiry': '2025-02-10'},
      {'name': 'Jane Smith', 'plan': 'Quarterly', 'status': 'Active', 'joined': '2024-12-15', 'expiry': '2025-03-15'},
      {'name': 'Mike Johnson', 'plan': 'Yearly', 'status': 'Frozen', 'joined': '2024-06-01', 'expiry': '2025-06-01'},
    ];

    return Column(
      children: [
        _buildSummaryCards([
          {'title': 'Total Members', 'value': '248', 'icon': Icons.people, 'color': Colors.blue},
          {'title': 'Active', 'value': '210', 'icon': Icons.check_circle, 'color': Colors.green},
          {'title': 'Frozen', 'value': '18', 'icon': Icons.pause_circle, 'color': Colors.orange},
          {'title': 'Expired', 'value': '20', 'icon': Icons.cancel, 'color': Colors.red},
        ]),
        const Divider(),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Member Details', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _exportData('membership'),
                icon: Icon(Icons.file_download, size: 18.sp),
                label: const Text('Export CSV'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: mockData.length,
            itemBuilder: (context, index) {
              final item = mockData[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    child: Text(item['name']![0], style: const TextStyle(color: AppTheme.primary)),
                  ),
                  title: Text(item['name']!),
                  subtitle: Text('${item['plan']} • Joined ${item['joined']}'),
                  trailing: Chip(
                    label: Text(item['status']!, style: TextStyle(fontSize: 12.sp)),
                    backgroundColor: item['status'] == 'Active'
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAccountsReport() {
    final mockData = [
      {'date': '2025-01-15', 'member': 'John Doe', 'type': 'Membership', 'amount': '₹5,000', 'mode': 'UPI', 'status': 'Paid'},
      {'date': '2025-01-16', 'member': 'Jane Smith', 'type': 'PT Session', 'amount': '₹2,000', 'mode': 'Cash', 'status': 'Paid'},
      {'date': '2025-01-17', 'member': 'Mike Johnson', 'type': 'Membership', 'amount': '₹12,000', 'mode': 'Card', 'status': 'Pending'},
    ];

    return Column(
      children: [
        _buildSummaryCards([
          {'title': 'Total Revenue', 'value': '₹5.2L', 'icon': Icons.attach_money, 'color': Colors.green},
          {'title': 'Pending', 'value': '₹45K', 'icon': Icons.pending, 'color': Colors.orange},
          {'title': 'Refunded', 'value': '₹8K', 'icon': Icons.money_off, 'color': Colors.red},
          {'title': 'Transactions', 'value': '142', 'icon': Icons.receipt, 'color': Colors.blue},
        ]),
        const Divider(),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Transaction Details', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _exportData('accounts'),
                icon: Icon(Icons.file_download, size: 18.sp),
                label: const Text('Export CSV'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: mockData.length,
            itemBuilder: (context, index) {
              final item = mockData[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    item['status'] == 'Paid' ? Icons.check_circle : Icons.pending,
                    color: item['status'] == 'Paid' ? Colors.green : Colors.orange,
                  ),
                  title: Text(item['member']!),
                  subtitle: Text('${item['type']} • ${item['mode']} • ${item['date']}'),
                  trailing: Text(
                    item['amount']!,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEnquiryReport() {
    final mockData = [
      {'date': '2025-01-10', 'name': 'Sarah Connor', 'interest': 'Gym + PT', 'status': 'Follow-up', 'source': 'Walk-in'},
      {'date': '2025-01-12', 'name': 'Tom Hardy', 'interest': 'Yoga', 'status': 'Converted', 'source': 'Website'},
      {'date': '2025-01-14', 'name': 'Alice Wonder', 'interest': 'Swimming', 'status': 'Lost', 'source': 'Referral'},
    ];

    return Column(
      children: [
        _buildSummaryCards([
          {'title': 'Total Enquiries', 'value': '85', 'icon': Icons.person_add, 'color': Colors.purple},
          {'title': 'Converted', 'value': '42', 'icon': Icons.thumb_up, 'color': Colors.green},
          {'title': 'Follow-up', 'value': '28', 'icon': Icons.phone, 'color': Colors.orange},
          {'title': 'Lost', 'value': '15', 'icon': Icons.cancel, 'color': Colors.red},
        ]),
        const Divider(),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Enquiry Details', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _exportData('enquiry'),
                icon: Icon(Icons.file_download, size: 18.sp),
                label: const Text('Export CSV'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: mockData.length,
            itemBuilder: (context, index) {
              final item = mockData[index];
              Color statusColor = Colors.grey;
              if (item['status'] == 'Converted') statusColor = Colors.green;
              if (item['status'] == 'Follow-up') statusColor = Colors.orange;
              if (item['status'] == 'Lost') statusColor = Colors.red;

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withValues(alpha: 0.2),
                    child: Icon(
                      item['status'] == 'Converted' ? Icons.check : Icons.person_outline,
                      color: statusColor,
                    ),
                  ),
                  title: Text(item['name']!),
                  subtitle: Text('${item['interest']} • ${item['source']} • ${item['date']}'),
                  trailing: Chip(
                    label: Text(item['status']!, style: TextStyle(fontSize: 12.sp)),
                    backgroundColor: statusColor.withValues(alpha: 0.2),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceReport() {
    final mockData = [
      {'member': 'John Doe', 'checkIn': '06:30 AM', 'checkOut': '08:00 AM', 'date': '2025-01-15', 'duration': '1h 30m'},
      {'member': 'Jane Smith', 'checkIn': '07:00 AM', 'checkOut': '08:30 AM', 'date': '2025-01-15', 'duration': '1h 30m'},
      {'member': 'Mike Johnson', 'checkIn': '05:45 AM', 'checkOut': '07:15 AM', 'date': '2025-01-15', 'duration': '1h 30m'},
    ];

    return Column(
      children: [
        _buildSummaryCards([
          {'title': 'Total Check-ins', 'value': '342', 'icon': Icons.login, 'color': Colors.blue},
          {'title': 'Avg Daily', 'value': '68', 'icon': Icons.trending_up, 'color': Colors.green},
          {'title': 'Peak Hour', 'value': '7-9 AM', 'icon': Icons.access_time, 'color': Colors.orange},
          {'title': 'Absentees', 'value': '24', 'icon': Icons.person_off, 'color': Colors.red},
        ]),
        const Divider(),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Attendance Log', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _exportData('attendance'),
                icon: Icon(Icons.file_download, size: 18.sp),
                label: const Text('Export CSV'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: mockData.length,
            itemBuilder: (context, index) {
              final item = mockData[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.login, color: AppTheme.primary),
                  title: Text(item['member']!),
                  subtitle: Text('${item['checkIn']} - ${item['checkOut']} • ${item['duration']}'),
                  trailing: Text(item['date']!, style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(List<Map<String, dynamic>> cards) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: cards
            .map((card) => Expanded(
                  child: Card(
                    color: (card['color'] as Color).withValues(alpha: 0.08),
                    elevation: 0,
                    child: Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        children: [
                          Icon(card['icon'] as IconData, color: card['color'] as Color, size: 26.sp),
                          SizedBox(height: 8.h),
                          Text(
                            card['value'] as String,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: card['color'] as Color,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            card['title'] as String,
                            style: TextStyle(fontSize: 11.sp, color: AppTheme.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  void _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _applyFilters() {
    Get.snackbar('Filters Applied', 'Report updated with selected filters');
  }

  void _exportCurrentReport() {
    final reportNames = ['Membership', 'Accounts', 'Enquiry', 'Attendance'];
    final current = reportNames[_tabController.index];
    Get.snackbar('Export Started', '$current report is being exported...');
  }

  void _exportData(String reportType) {
    Get.snackbar('Export', '$reportType data exported to CSV');
  }
}
