import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class RenewalTargetDistributionPage extends StatefulWidget {
  const RenewalTargetDistributionPage({super.key});

  @override
  State<RenewalTargetDistributionPage> createState() => _RenewalTargetDistributionPageState();
}

class _RenewalTargetDistributionPageState extends State<RenewalTargetDistributionPage> {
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

  @override
  void dispose() {
    _targetAmountController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final monthStr = _targetMonth != null
          ? DateFormat('yyyy-MM').format(_targetMonth!)
          : DateFormat('yyyy-MM').format(DateTime.now());

      print('📡 Fetching renewal targets for $monthStr...');
      final targetsResponse = await api.ptManagerApi.getRenewalTargets(params: {'month': monthStr});
      final trainersResponse = await api.ptManagerApi.getTrainers();
      
      print('✅ Targets response: ${targetsResponse.runtimeType}');
      print('✅ Trainers response: ${trainersResponse.runtimeType}');

      List<Map<String, dynamic>> targetsList = [];
      if (targetsResponse is List) {
        targetsList = List<Map<String, dynamic>>.from(targetsResponse.map((item) => item as Map<String, dynamic>));
      } else if (targetsResponse is Map) {
        final listData = targetsResponse['data'];
        if (listData is List) {
          targetsList = List<Map<String, dynamic>>.from(listData.map((item) => item as Map<String, dynamic>));
        }
        _monthlyTarget = targetsResponse['monthly_target'] != null
            ? Map<String, dynamic>.from(targetsResponse['monthly_target'])
            : null;
      }

      List<Map<String, dynamic>> trainersList = [];
      if (trainersResponse is List) {
        trainersList = List<Map<String, dynamic>>.from(trainersResponse.map((item) => item as Map<String, dynamic>));
      } else if (trainersResponse is Map) {
        final listData = trainersResponse['data'];
        if (listData is List) {
          trainersList = List<Map<String, dynamic>>.from(listData.map((item) => item as Map<String, dynamic>));
        }
      }

      print('✅ Found ${targetsList.length} targets and ${trainersList.length} trainers');
      setState(() {
        _targets = targetsList;
        _trainers = trainersList;
      });
    } catch (e) {
      print('❌ Error fetching data: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch data. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _targets = [];
          _trainers = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
      await api.ptManagerApi.createRenewalTarget({
        'trainer_id': _selectedTrainerId,
        'target_amount': double.tryParse(_targetAmountController.text) ?? 0,
        'target_month': DateFormat('yyyy-MM').format(_targetMonth!),
      });

      Get.snackbar('Success', 'Target assigned successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _selectedTrainerId = null;
        _targetAmountController.clear();
      });
      _fetchData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to assign target: ${e.toString()}');
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(NeonTheme.spacingMD),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: NeonTheme.spacingXS),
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
    final totalTarget = _targets.fold<double>(
      0,
      (sum, t) => sum + (double.tryParse(t['target_amount']?.toString() ?? '0') ?? 0),
    );
    final totalAchieved = _targets.fold<double>(
      0,
      (sum, t) => sum + (double.tryParse(t['achieved_amount']?.toString() ?? '0') ?? 0),
    );
    final progress = totalTarget > 0 ? (totalAchieved / totalTarget) : 0.0;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        color: NeonTheme.neonPink.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.track_changes_rounded,
                        color: NeonTheme.neonPink,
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
                            'RENEWAL TARGET DISTRIBUTION',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage renewal target distribution',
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
            // Loading State
            if (_loading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: NeonTheme.neonPink,
                  ),
                ),
              )
            else
              // Content
              RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonPink,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                      // Stats Row
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  title: 'Total Target',
                                  value: '₹${totalTarget.toStringAsFixed(0)}',
                                  icon: Icons.track_changes_rounded,
                                  color: NeonTheme.neonBlue,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _buildStatCard(
                                  title: 'Achieved',
                                  value: '₹${totalAchieved.toStringAsFixed(0)}',
                                  icon: Icons.check_circle_rounded,
                                  color: NeonTheme.neonGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: _buildStatCard(
                            title: 'Progress',
                            value: '${(progress * 100).toStringAsFixed(1)}%',
                            icon: Icons.trending_up_rounded,
                            color: NeonTheme.neonYellow,
                          ),
                        ),
                      ),
                      // Month Selector
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(NeonTheme.spacingLG),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPink,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Target Month: ${_targetMonth != null ? DateFormat('MMMM yyyy').format(_targetMonth!) : 'N/A'}',
                                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                ElevatedButton(
                                  onPressed: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: _targetMonth ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now().add(const Duration(days: 365)),
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme: ColorScheme.dark(
                                              primary: NeonTheme.neonPink,
                                              surface: NeonTheme.bgCard,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (date != null) {
                                      setState(() {
                                        _targetMonth = DateTime(date.year, date.month, 1);
                                      });
                                      _fetchData();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: NeonTheme.neonPink,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.calendar_today_rounded, size: 18.sp),
                                      SizedBox(width: NeonTheme.spacingSM),
                                      Text('Change', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Form
                      if (_showForm)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            child: PremiumCard(
                              padding: EdgeInsets.all(NeonTheme.spacingXL),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Assign Target', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                                    SizedBox(height: NeonTheme.spacingXL),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.95),
                                        borderRadius: BorderRadius.circular(16.r),
                                      ),
                                      child: DropdownButtonFormField<String>(
                                        value: _selectedTrainerId,
                                        decoration: InputDecoration(
                                          labelText: 'Trainer *',
                                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                          border: InputBorder.none,
                                          prefixIcon: Icon(Icons.person_rounded, color: NeonTheme.textSecondary),
                                        ),
                                        dropdownColor: Colors.white,
                                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                        items: _trainers.map((trainer) {
                                          final trainerId = (trainer['id'] ?? trainer['_id'] ?? '').toString();
                                          final trainerName = trainer['name'] ?? 'Unknown';
                                          return DropdownMenuItem(
                                            value: trainerId,
                                            child: Text(
                                              trainerName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) => setState(() => _selectedTrainerId = value),
                                        validator: (value) => value == null ? 'Please select a trainer' : null,
                                      ),
                                    ),
                                    SizedBox(height: NeonTheme.spacingLG),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.95),
                                        borderRadius: BorderRadius.circular(16.r),
                                      ),
                                      child: TextFormField(
                                        controller: _targetAmountController,
                                        keyboardType: TextInputType.number,
                                        validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                        decoration: InputDecoration(
                                          labelText: 'Target Amount (₹) *',
                                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                          prefixIcon: Icon(Icons.currency_rupee_rounded, color: NeonTheme.textSecondary),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16.r),
                                            borderSide: BorderSide.none,
                                          ),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(0.95),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: NeonTheme.spacingXL),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: _createTarget,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: NeonTheme.neonGreen,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                            ),
                                            child: Text('Assign', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                        SizedBox(width: NeonTheme.spacingMD),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => setState(() => _showForm = false),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: NeonTheme.bgCardLight,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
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
                      // Targets List
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: Text('Trainer Targets', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                      if (_targets.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            child: PremiumCard(
                              padding: EdgeInsets.all(NeonTheme.spacing4XL),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonPink,
                              child: Column(
                                children: [
                                  Icon(Icons.assignment_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: NeonTheme.spacingLG),
                                  Text('No targets assigned', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildTargetCard(_targets[index]),
                              );
                            },
                            childCount: _targets.length,
                          ),
                        ),
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  ],
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonPink,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Cancel' : 'New Target',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
    );
  }

  Widget _buildTargetCard(Map<String, dynamic> target) {
    final targetAmount = double.tryParse(target['target_amount']?.toString() ?? '0') ?? 0;
    final achievedAmount = double.tryParse(target['achieved_amount']?.toString() ?? '0') ?? 0;
    final progress = targetAmount > 0 ? (achievedAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
    final trainerName = target['trainer_name'] ?? 'Unknown Trainer';
    final progressColor = progress >= 1.0
        ? NeonTheme.neonGreen
        : progress >= 0.5
            ? NeonTheme.neonYellow
            : NeonTheme.neonRed;

    final initials = trainerName.isNotEmpty
        ? trainerName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return PremiumCard(
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      borderRadius: 16.0,
      accentColor: progressColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [NeonTheme.neonPink, NeonTheme.neonPink.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonPink.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: NeonTheme.spacingLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trainerName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp, color: Colors.white)),
                    SizedBox(height: NeonTheme.spacingXS),
                    Text('Target: ₹${targetAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
                decoration: BoxDecoration(
                  color: progressColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: progressColor),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: NeonTheme.spacingMD),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Target', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: NeonTheme.spacingXS),
                    Text('₹${targetAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('Achieved', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: NeonTheme.spacingXS),
                    Text('₹${achievedAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Remaining', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: NeonTheme.spacingXS),
                    Text('₹${(targetAmount - achievedAmount).toStringAsFixed(0)}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: NeonTheme.spacingMD),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress > 1.0 ? 1.0 : progress,
              backgroundColor: NeonTheme.bgCardLight,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8.h,
            ),
          ),
        ],
      ),
    );
  }
}
