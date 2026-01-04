import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.statCard(color),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paidRecords = _bcRecords.where((r) => r['payment_status'] == 'paid').length;
    final totalRevenue = _bcRecords.fold<double>(0, (sum, r) => sum + (double.tryParse(r['amount']?.toString() ?? '0') ?? 0));

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Non-member Paid BC',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchRecords,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: 'Total Records',
                            value: '${_bcRecords.length}',
                            icon: Icons.person_rounded,
                            color: NeonTheme.neonBlue,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            title: 'Paid',
                            value: '$paidRecords',
                            icon: Icons.check_circle_rounded,
                            color: NeonTheme.neonGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    _buildStatCard(
                      title: 'Total Revenue',
                      value: '₹${totalRevenue.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee_rounded,
                      color: NeonTheme.neonGreen,
                    ),
                    SizedBox(height: 24.h),
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add BC Record',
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
                                  prefixIcon: Icon(Icons.person_rounded),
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
                                  prefixIcon: Icon(Icons.phone_rounded),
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
                                  prefixIcon: Icon(Icons.email_rounded),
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
                                  prefixIcon: Icon(Icons.currency_rupee_rounded),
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
                                  prefixIcon: Icon(Icons.note_rounded),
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
                    Text(
                      'BC Records',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_bcRecords.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.person_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No records',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._bcRecords.map((record) => _buildRecordCard(record)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> record) {
    final status = record['payment_status'] ?? 'pending';
    final statusColor = status == 'paid' ? NeonTheme.neonGreen : NeonTheme.neonYellow;

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: statusColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
                child: Icon(Icons.person_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['name'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      record['phone'] ?? 'N/A',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(status.toUpperCase(), style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: statusColor.withOpacity(0.2),
                labelStyle: TextStyle(color: statusColor),
                side: BorderSide(color: statusColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Amount', '₹${record['amount'] ?? '0'}'),
              _buildInfoItem('Email', record['email'] ?? 'N/A'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: NeonTheme.textSecondary,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
            color: Colors.white,
          ),
        ),
      ],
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
