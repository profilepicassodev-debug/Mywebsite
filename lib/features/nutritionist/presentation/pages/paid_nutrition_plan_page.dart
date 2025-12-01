import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class PaidNutritionPlanPage extends StatefulWidget {
  const PaidNutritionPlanPage({super.key});

  @override
  State<PaidNutritionPlanPage> createState() => _PaidNutritionPlanPageState();
}

class _PaidNutritionPlanPageState extends State<PaidNutritionPlanPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _plans = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _paymentStatus = 'pending';

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/nutritionist/paid-nutrition-plans');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _plans = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch plans');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createPlan() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/nutritionist/paid-nutrition-plans',
        body: {
          'member_id': _memberIdController.text,
          'amount': _amountController.text,
          'payment_status': _paymentStatus,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Plan created');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _amountController.clear();
          _notesController.clear();
        });
        _fetchPlans();
      } else {
        Get.snackbar('Error', 'Failed to create plan');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create plan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingPayments = _plans.where((p) => p['payment_status'] == 'pending' || p['payment_status'] == 'partial').length;
    final totalRevenue = _plans.fold<double>(0, (sum, p) => sum + (double.tryParse(p['amount']?.toString() ?? '0') ?? 0));

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Paid Nutrition Plans',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Pending Payments',
                          value: '$pendingPayments',
                          icon: Icons.pending,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Total Revenue',
                          value: '₹${totalRevenue.toStringAsFixed(0)}',
                          icon: Icons.currency_rupee,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create Paid Plan',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Amount (₹) *',
                              controller: _amountController,
                              hintText: 'Enter amount',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _paymentStatus,
                              decoration: InputDecoration(
                                labelText: 'Payment Status',
                                prefixIcon: Icon(Icons.payment),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                                DropdownMenuItem(value: 'partial', child: Text('Partial')),
                                DropdownMenuItem(value: 'paid', child: Text('Paid')),
                              ],
                              onChanged: (value) => setState(() => _paymentStatus = value ?? 'pending'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createPlan,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Plans',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_plans.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.description_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No plans',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._plans.map((plan) => _buildPlanCard(plan)),
                ],
              ),
            ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.currency_rupee, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${plan['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: plan['payment_status'] ?? 'pending',
                variant: plan['payment_status'] == 'paid'
                    ? BadgeVariant.success
                    : plan['payment_status'] == 'partial'
                        ? BadgeVariant.warning
                        : BadgeVariant.error,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Amount', '₹${plan['amount'] ?? '0'}'),
              _buildInfoItem('Status', plan['payment_status'] ?? 'N/A'),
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
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

