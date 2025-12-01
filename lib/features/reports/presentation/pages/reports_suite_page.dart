import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Admin Reports Suite',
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
            icon: const Icon(Icons.file_download, color: AppTheme.pureWhite),
            onPressed: _exportCurrentReport,
            tooltip: 'Export Current Report',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.pureWhite,
          indicatorWeight: 3.h,
          labelColor: AppTheme.pureWhite,
          unselectedLabelColor: AppTheme.pureWhite.withValues(alpha: 0.7),
          labelStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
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
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: _pickDateRange,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.lightGray),
                      borderRadius: BorderRadius.circular(12.r),
                      color: AppTheme.offWhite,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18.sp, color: AppTheme.primaryBlue),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            _dateRange != null
                                ? '${DateFormat('MMM d').format(_dateRange!.start)} - ${DateFormat('MMM d, y').format(_dateRange!.end)}'
                                : 'Select Date Range',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 1,
                child: ElevatedButton.icon(
                  onPressed: _applyFilters,
                  icon: Icon(Icons.filter_list, size: 16.sp),
                  label: Text('Apply', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: AppTheme.pureWhite,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
          if (_tabController.index == 0 || _tabController.index == 3) ...[
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 14.sp),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.lightGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.lightGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.primaryBlue, width: 2),
                      ),
                      filled: true,
                      fillColor: AppTheme.offWhite,
                    ),
                    items: ['All', 'Active', 'Inactive', 'Frozen', 'Expired']
                        .map((s) => DropdownMenuItem<String>(
                              value: s, 
                              child: Text(s, style: TextStyle(fontSize: 14.sp, color: AppTheme.textPrimary)),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val!),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedPlan,
                    decoration: InputDecoration(
                      labelText: 'Plan',
                      labelStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 14.sp),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.lightGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.lightGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppTheme.primaryBlue, width: 2),
                      ),
                      filled: true,
                      fillColor: AppTheme.offWhite,
                    ),
                    items: ['All', 'Monthly', 'Quarterly', 'Yearly', 'PT']
                        .map((p) => DropdownMenuItem<String>(
                              value: p, 
                              child: Text(p, style: TextStyle(fontSize: 14.sp, color: AppTheme.textPrimary)),
                            ))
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
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          height: 1.h,
          color: AppTheme.lightGray,
        ),
        Padding(
          padding: EdgeInsets.all(20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Member Details', 
                style: TextStyle(
                  fontSize: 18.sp, 
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _exportData('membership'),
                icon: Icon(Icons.file_download, size: 18.sp, color: AppTheme.primaryBlue),
                label: Text(
                  'Export CSV',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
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
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                child: Card(
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    leading: CircleAvatar(
                      radius: 24.r,
                      backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      child: Text(
                        item['name']![0], 
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(
                      item['name']!,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '${item['plan']} • Joined ${item['joined']}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: item['status'] == 'Active'
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: item['status'] == 'Active'
                              ? Colors.green.withValues(alpha: 0.3)
                              : Colors.orange.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        item['status']!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: item['status'] == 'Active' ? Colors.green : Colors.orange,
                        ),
                      ),
                    ),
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
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          height: 1.h,
          color: AppTheme.lightGray,
        ),
        Padding(
          padding: EdgeInsets.all(20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaction Details', 
                style: TextStyle(
                  fontSize: 18.sp, 
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _exportData('accounts'),
                icon: Icon(Icons.file_download, size: 18.sp, color: AppTheme.primaryBlue),
                label: Text(
                  'Export CSV',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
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
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                child: Card(
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    leading: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: item['status'] == 'Paid' 
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item['status'] == 'Paid' ? Icons.check_circle : Icons.pending,
                        color: item['status'] == 'Paid' ? Colors.green : Colors.orange,
                        size: 20.sp,
                      ),
                    ),
                    title: Text(
                      item['member']!,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '${item['type']} • ${item['mode']} • ${item['date']}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    trailing: Text(
                      item['amount']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w700, 
                        fontSize: 16.sp,
                        color: AppTheme.textPrimary,
                      ),
                    ),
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
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          height: 1.h,
          color: AppTheme.lightGray,
        ),
        Padding(
          padding: EdgeInsets.all(20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Enquiry Details', 
                style: TextStyle(
                  fontSize: 18.sp, 
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _exportData('enquiry'),
                icon: Icon(Icons.file_download, size: 18.sp, color: AppTheme.primaryBlue),
                label: Text(
                  'Export CSV',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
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

              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                child: Card(
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    leading: CircleAvatar(
                      radius: 24.r,
                      backgroundColor: statusColor.withValues(alpha: 0.1),
                      child: Icon(
                        item['status'] == 'Converted' ? Icons.check : Icons.person_outline,
                        color: statusColor,
                        size: 20.sp,
                      ),
                    ),
                    title: Text(
                      item['name']!,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '${item['interest']} • ${item['source']} • ${item['date']}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        item['status']!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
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
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          height: 1.h,
          color: AppTheme.lightGray,
        ),
        Padding(
          padding: EdgeInsets.all(20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendance Log', 
                style: TextStyle(
                  fontSize: 18.sp, 
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _exportData('attendance'),
                icon: Icon(Icons.file_download, size: 18.sp, color: AppTheme.primaryBlue),
                label: Text(
                  'Export CSV',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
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
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                child: Card(
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    leading: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.login, 
                        color: AppTheme.primaryBlue,
                        size: 20.sp,
                      ),
                    ),
                    title: Text(
                      item['member']!,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '${item['checkIn']} - ${item['checkOut']} • ${item['duration']}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    trailing: Text(
                      item['date']!,
                      style: TextStyle(
                        fontSize: 12.sp, 
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 1.2,
        ),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return Card(
            color: (card['color'] as Color).withValues(alpha: 0.08),
            elevation: 2,
            shadowColor: (card['color'] as Color).withValues(alpha: 0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: (card['color'] as Color).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      card['icon'] as IconData, 
                      color: card['color'] as Color, 
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    card['value'] as String,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: card['color'] as Color,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    card['title'] as String,
                    style: TextStyle(
                      fontSize: 12.sp, 
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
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
