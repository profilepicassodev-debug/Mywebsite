import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class RenewalTargetDistributionPage extends StatefulWidget {
  const RenewalTargetDistributionPage({super.key});

  @override
  State<RenewalTargetDistributionPage> createState() => _RenewalTargetDistributionPageState();
}

class _RenewalTargetDistributionPageState extends State<RenewalTargetDistributionPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _targets = [];
  List<Map<String, dynamic>> _trainers = [];
  Map<String, dynamic>? _monthlyTarget;
  final _formKey = GlobalKey<FormState>();
  String? _selectedTrainerId;
  final _targetAmountController = TextEditingController();
  DateTime? _targetMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _targetMonth = DateTime(now.year, now.month, 1);
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final monthStr = _targetMonth != null
          ? DateFormat('yyyy-MM').format(_targetMonth!)
          : DateFormat('yyyy-MM').format(DateTime.now());

      final targetsResponse = await _apiService.get(
        '/pt-manager/renewal-targets',
        queryParams: {'month': monthStr},
      );
      final trainersResponse = await _apiService.get('/pt-manager/trainers');

      if (targetsResponse.statusCode == 200 && trainersResponse.statusCode == 200) {
        final targetsData = json.decode(targetsResponse.body);
        final trainersData = json.decode(trainersResponse.body);

        setState(() {
          _targets = List<Map<String, dynamic>>.from(
            targetsData['data'] ?? targetsData ?? [],
          );
          _trainers = List<Map<String, dynamic>>.from(
            trainersData['data'] ?? trainersData ?? [],
          );
          _monthlyTarget = targetsData['monthly_target'] != null
              ? Map<String, dynamic>.from(targetsData['monthly_target'])
              : null;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createTarget() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTrainerId == null) {
      Get.snackbar('Error', 'Please select a trainer');
      return;
    }
    if (_targetMonth == null) {
      Get.snackbar('Error', 'Please select target month');
      return;
    }

    try {
      final response = await _apiService.post(
        '/pt-manager/renewal-targets',
        body: {
          'trainer_id': _selectedTrainerId,
          'target_amount': double.tryParse(_targetAmountController.text) ?? 0,
          'target_month': DateFormat('yyyy-MM').format(_targetMonth!),
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Target assigned');
        setState(() {
          _showForm = false;
          _selectedTrainerId = null;
          _targetAmountController.clear();
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to assign target');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to assign target');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalTarget = _targets.fold<double>(
      0,
      (sum, t) => sum + (double.tryParse(t['target_amount']?.toString() ?? '0') ?? 0),
    );
    final totalAchieved = _targets.fold<double>(
      0,
      (sum, t) => sum + (double.tryParse(t['achieved_amount']?.toString() ?? '0') ?? 0),
    );

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Renewal Target Distribution',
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
                          title: 'Total Target',
                          value: '₹${totalTarget.toStringAsFixed(0)}',
                          icon: Icons.track_changes,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Achieved',
                          value: '₹${totalAchieved.toStringAsFixed(0)}',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  StatCard(
                    title: 'Progress',
                    value: totalTarget > 0
                        ? '${((totalAchieved / totalTarget) * 100).toStringAsFixed(1)}%'
                        : '0%',
                    icon: Icons.trending_up,
                    color: AppTheme.warning,
                  ),
                  SizedBox(height: 24.h),
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Target Month: ${_targetMonth != null ? DateFormat('MMMM yyyy').format(_targetMonth!) : 'N/A'}',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GlassButton.secondary(
                          label: 'Change',
                          icon: Icons.calendar_today,
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _targetMonth ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() {
                                _targetMonth = DateTime(date.year, date.month, 1);
                              });
                              _fetchData();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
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
                              'Assign Target',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _selectedTrainerId,
                              decoration: InputDecoration(
                                labelText: 'Trainer *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _trainers.map((trainer) {
                                return DropdownMenuItem(
                                  value: trainer['id']?.toString() ?? trainer['_id']?.toString(),
                                  child: Text(trainer['name'] ?? 'Unknown'),
                                );
                              }).toList(),
                              onChanged: (value) => setState(() => _selectedTrainerId = value),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Target Amount (₹) *',
                              controller: _targetAmountController,
                              hintText: 'Enter target amount',
                              prefixIcon: Icons.currency_rupee,
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Assign',
                                    onPressed: _createTarget,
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
                    'Trainer Targets',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_targets.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.assignment_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No targets assigned',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._targets.map((target) => _buildTargetCard(target)),
                ],
              ),
            ),
    );
  }

  Widget _buildTargetCard(Map<String, dynamic> target) {
    final targetAmount = double.tryParse(target['target_amount']?.toString() ?? '0') ?? 0;
    final achievedAmount = double.tryParse(target['achieved_amount']?.toString() ?? '0') ?? 0;
    final progress = targetAmount > 0 ? (achievedAmount / targetAmount) : 0.0;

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
                      AppTheme.success.withValues(alpha: 0.3),
                      AppTheme.success.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      target['trainer_name'] ?? 'Unknown Trainer',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Target: ₹${targetAmount.toStringAsFixed(0)}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: '${(progress * 100).toStringAsFixed(0)}%',
                variant: progress >= 1.0
                    ? BadgeVariant.success
                    : progress >= 0.5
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
              _buildInfoItem('Target', '₹${targetAmount.toStringAsFixed(0)}'),
              _buildInfoItem('Achieved', '₹${achievedAmount.toStringAsFixed(0)}'),
              _buildInfoItem('Remaining', '₹${(targetAmount - achievedAmount).toStringAsFixed(0)}'),
            ],
          ),
          SizedBox(height: 12.h),
          LinearProgressIndicator(
            value: progress > 1.0 ? 1.0 : progress,
            backgroundColor: AppTheme.lightGray,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0
                  ? AppTheme.success
                  : progress >= 0.5
                      ? AppTheme.warning
                      : AppTheme.error,
            ),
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
    _targetAmountController.dispose();
    super.dispose();
  }
}

