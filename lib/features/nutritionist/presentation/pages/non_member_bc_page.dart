import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class NonMemberBCPage extends StatefulWidget {
  const NonMemberBCPage({super.key});

  @override
  State<NonMemberBCPage> createState() => _NonMemberBCPageState();
}

class _NonMemberBCPageState extends State<NonMemberBCPage> {
  final apiService = api.ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _bcRecords = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _paymentStatus = 'pending';

  @override
  void initState() {
    super.initState();
    _fetchRecords();
  }

  Future<void> _fetchRecords() async {
    setState(() => _loading = true);
    try {
      final response = await apiService.get('/nutrition/non-member-bc');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> recordsList = [];
      if (data is Map<String, dynamic>) {
        final recordsData = data['data'];
        if (recordsData is List) {
          recordsList = (recordsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _bcRecords = recordsList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch records');
      setState(() => _loading = false);
    }
  }

  Future<void> _createRecord() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await apiService.post(
        '/nutrition/non-member-bc',
        body: {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'amount': _amountController.text,
          'payment_status': _paymentStatus,
          'notes': _notesController.text,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'BC record created');
        setState(() {
          _showForm = false;
          _nameController.clear();
          _phoneController.clear();
          _emailController.clear();
          _amountController.clear();
          _notesController.clear();
        });
        _fetchRecords();
      } else {
        Get.snackbar('Error', 'Failed to create record');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create record');
    }
  }


  @override
  Widget build(BuildContext context) {
    final paidRecords = _bcRecords.where((r) => r['payment_status'] == 'paid').length;
    final totalRevenue = _bcRecords.fold<double>(0, (sum, r) => sum + (double.tryParse(r['amount']?.toString() ?? '0') ?? 0));

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Record',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchRecords,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.psychology_rounded,
                                color: NeonTheme.neonPurple,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'NON-MEMBER PAID BC',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage non-member BC records',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: PremiumStatCard(
                                    title: 'Total Records',
                                    value: '${_bcRecords.length}',
                                    icon: Icons.person_rounded,
                                    accentColor: NeonTheme.neonBlue,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: PremiumStatCard(
                                    title: 'Paid',
                                    value: '$paidRecords',
                                    icon: Icons.check_circle_rounded,
                                    accentColor: NeonTheme.neonGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            PremiumStatCard(
                              title: 'Total Revenue',
                              value: '₹${totalRevenue.toStringAsFixed(0)}',
                              icon: Icons.currency_rupee_rounded,
                              accentColor: NeonTheme.neonGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPurple,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Create BC Record',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  TextFormField(
                                    controller: _nameController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Name *',
                                      hintText: 'Enter name',
                                      prefixIcon: Icon(Icons.person_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter name';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _phoneController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      labelText: 'Phone *',
                                      hintText: 'Enter phone number',
                                      prefixIcon: Icon(Icons.phone_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter phone number';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _emailController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: 'Email',
                                      hintText: 'Enter email',
                                      prefixIcon: Icon(Icons.email_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _amountController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Amount (₹) *',
                                      hintText: 'Enter amount',
                                      prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter amount';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  DropdownButtonFormField<String>(
                                    value: _paymentStatus,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Payment Status',
                                      prefixIcon: Icon(Icons.payment_rounded, color: Colors.black),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    dropdownColor: Colors.white,
                                    items: [
                                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                                      DropdownMenuItem(value: 'paid', child: Text('Paid')),
                                    ],
                                    onChanged: (value) => setState(() => _paymentStatus = value ?? 'pending'),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _notesController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      labelText: 'Notes',
                                      hintText: 'Additional notes',
                                      prefixIcon: Icon(Icons.note_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createRecord,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonGreen,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.bgCardLight,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Records List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'BC RECORDS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Records List
                    ...(_bcRecords.isEmpty
                        ? [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No records',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ]
                        : [
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: _buildRecordCard(_bcRecords[index]),
                                  );
                                },
                                childCount: _bcRecords.length,
                              ),
                            ),
                          ]),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> record) {
    final status = record['payment_status'] ?? 'pending';
    final statusColor = status == 'paid' ? NeonTheme.neonGreen : NeonTheme.neonYellow;
    final amount = record['amount'] ?? '0';
    final subtitle = '₹$amount • ${record['phone'] ?? ''}';

    return PremiumListCard(
      title: record['name'] ?? 'Unknown',
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: Icons.person_rounded,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
