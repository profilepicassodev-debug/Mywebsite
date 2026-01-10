import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class MembershipPlansPage extends StatefulWidget {
  const MembershipPlansPage({super.key});

  @override
  State<MembershipPlansPage> createState() => _MembershipPlansPageState();
}

class _MembershipPlansPageState extends State<MembershipPlansPage> {
  List<Map<String, dynamic>> _plans = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    setState(() => _loading = true);
    try {
      final response = await api.membershipPlansApi.getAll();
      List<Map<String, dynamic>> plansList = [];
      
      if (response is List) {
        plansList = List<Map<String, dynamic>>.from((response as List).map((e) => e as Map<String, dynamic>));
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            plansList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          plansList = [];
        }
      }
      
      setState(() {
        _plans = plansList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load membership plans: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredPlans {
    if (_searchQuery.isEmpty) return _plans;
    return _plans.where((plan) {
      final name = (plan['name'] ?? '').toString().toLowerCase();
      final desc = (plan['description'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || desc.contains(query);
    }).toList();
  }

  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(price);
  }

  double _calculateEffectivePrice(Map<String, dynamic> plan) {
    final price = (plan['price'] ?? 0).toDouble();
    final discount = (plan['discount'] ?? 0).toDouble();
    return price * (1 - discount / 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPlanDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Plan',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchPlans,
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
                          color: NeonTheme.neonPink.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.card_membership_rounded,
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
                              'MEMBERSHIP PLANS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage membership plans',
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
              // Search Section
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: NeonTheme.bgCardLight),
                    ),
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: NeonTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search plans...',
                        hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                ),
              ),
              // Plans List
              _loading
                  ? SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : _filteredPlans.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.card_membership_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No plans found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Pull down to refresh',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: NeonTheme.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildPlanCard(_filteredPlans[index]),
                              );
                            },
                            childCount: _filteredPlans.length,
                          ),
                        ),
              // Bottom padding for FAB
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final effectivePrice = _calculateEffectivePrice(plan);
    final isPopular = plan['is_popular'] ?? false;
    final isActive = plan['is_active'] ?? true;
    final originalPrice = (plan['price'] ?? 0).toDouble();
    final discount = (plan['discount'] ?? 0).toDouble();
    
    String subtitle = '';
    if (plan['description'] != null && plan['description'].toString().isNotEmpty) {
      subtitle = plan['description'].toString();
    }
    
    String trailing = _formatPrice(effectivePrice);
    if (discount > 0) {
      trailing += ' (${discount.toInt()}% OFF)';
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingLG),
      child: PremiumCard(
        padding: EdgeInsets.all(NeonTheme.spacing2XL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan['name'] ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (isPopular)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonYellow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(100.r),
                      border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.4), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, color: NeonTheme.neonYellow, size: 14.sp),
                        SizedBox(width: NeonTheme.spacingXS),
                        Text(
                          'POPULAR',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: NeonTheme.neonYellow,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(height: NeonTheme.spacingMD),
            Row(
              children: [
                Text(
                  _formatPrice(effectivePrice),
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w900,
                    color: NeonTheme.neonGreen,
                    letterSpacing: -1.0,
                  ),
                ),
              if ((plan['discount'] ?? 0) > 0) ...[
                SizedBox(width: NeonTheme.spacingMD),
                Text(
                  _formatPrice((plan['price'] ?? 0).toDouble()),
                  style: TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: NeonTheme.textTertiary,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.neonRed.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(color: NeonTheme.neonRed.withOpacity(0.4), width: 1),
                  ),
                  child: Text(
                    '${plan['discount']}% OFF',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                      color: NeonTheme.neonRed,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ],
            ),
            if (plan['description'] != null) ...[
              SizedBox(height: NeonTheme.spacingLG),
              Text(
                plan['description'] ?? '',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: NeonTheme.textSecondary,
                ),
              ),
            ],
            if (plan['features'] != null && (plan['features'] as List).isNotEmpty) ...[
              SizedBox(height: NeonTheme.spacingLG),
            Text(
              'FEATURES',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: NeonTheme.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: (plan['features'] as List)
                  .map<Widget>((feature) => Container(
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCardLight,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          feature.toString(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            ],
            SizedBox(height: 20.h),
            Row(
              children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showPlanDialog(plan: plan),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonBlue,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Center(
                      child: Text(
                        'EDIT',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: NeonTheme.spacingMD),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    try {
                      await api.membershipPlansApi.update(plan['id'], {'is_active': !isActive});
                      Get.snackbar('Success', isActive ? 'Plan deactivated' : 'Plan activated', backgroundColor: NeonTheme.success, colorText: Colors.white);
                      _fetchPlans();
                    } catch (e) {
                      Get.snackbar('Error', 'Failed to update plan: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      color: isActive ? NeonTheme.neonRed : NeonTheme.neonGreen,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Center(
                      child: Text(
                        isActive ? 'DEACTIVATE' : 'ACTIVATE',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
                SizedBox(width: NeonTheme.spacingMD),
              GestureDetector(
                onTap: () => _deletePlan(plan),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.neonRed.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(color: NeonTheme.neonRed, width: 1),
                  ),
                  child: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 20.sp),
                ),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePlan(Map<String, dynamic> plan) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE PLAN',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${plan['name'] ?? 'this plan'}? This action cannot be undone.',
          style: TextStyle(color: NeonTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'CANCEL',
              style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'DELETE',
              style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.membershipPlansApi.delete(plan['id'] ?? plan['_id']);
        Get.snackbar('Success', 'Plan deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchPlans();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete plan: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showPlanDialog({Map<String, dynamic>? plan}) {
    final nameController = TextEditingController(text: plan?['name'] ?? '');
    final descriptionController = TextEditingController(text: plan?['description'] ?? '');
    final priceController = TextEditingController(text: plan?['price']?.toString() ?? '0');
    final durationController = TextEditingController(text: plan?['duration']?.toString() ?? '1');
    final discountController = TextEditingController(text: plan?['discount']?.toString() ?? '0');
    final maxEntriesPerDayController = TextEditingController(text: plan?['max_entries_per_day']?.toString() ?? '1');
    final maxEntriesPerWeekController = TextEditingController(text: plan?['max_entries_per_week']?.toString() ?? '7');
    final maxEntriesPerMonthController = TextEditingController(text: plan?['max_entries_per_month']?.toString() ?? '30');
    final featureController = TextEditingController();
    
    String selectedDurationUnit = plan?['duration_unit'] ?? 'months';
    bool isActive = plan?['is_active'] ?? true;
    bool isPopular = plan?['is_popular'] ?? false;
    List<String> features = List<String>.from(plan?['features'] ?? []);
    bool isSaving = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        plan == null ? 'CREATE PLAN' : 'EDIT PLAN',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 20.sp,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                
                // Name
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: nameController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Plan Name *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.label_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Description
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 40.h),
                        child: Icon(Icons.description_rounded, color: Colors.black54),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Price and Duration
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Price *',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.currency_rupee_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: durationController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Duration *',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Duration Unit and Discount
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: selectedDurationUnit,
                          decoration: InputDecoration(
                            labelText: 'Unit',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          dropdownColor: Colors.white,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          items: ['days', 'months', 'years'].map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(unit[0].toUpperCase() + unit.substring(1)),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => selectedDurationUnit = value ?? 'months'),
                        ),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: discountController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Discount (%)',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.percent_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Features
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FEATURES',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      if (features.isNotEmpty)
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: features.map((feature) => Chip(
                            label: Text(feature, style: TextStyle(fontSize: 12.sp)),
                            onDeleted: () => setState(() => features.remove(feature)),
                            deleteIcon: Icon(Icons.close, size: 16.sp),
                            backgroundColor: NeonTheme.bgCard,
                            labelStyle: TextStyle(color: Colors.white),
                          )).toList(),
                        ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: TextField(
                                controller: featureController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  hintText: 'Add feature',
                                  hintStyle: TextStyle(color: Colors.black54),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                ),
                                onSubmitted: (value) {
                                  if (value.trim().isNotEmpty) {
                                    setState(() {
                                      features.add(value.trim());
                                      featureController.clear();
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          SizedBox(width: NeonTheme.spacingMD),
                          IconButton(
                            icon: Icon(Icons.add_circle, color: NeonTheme.neonGreen, size: 36.sp),
                            onPressed: () {
                              if (featureController.text.trim().isNotEmpty) {
                                setState(() {
                                  features.add(featureController.text.trim());
                                  featureController.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Max Entries
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: maxEntriesPerDayController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Max/Day',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: maxEntriesPerWeekController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Max/Week',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: maxEntriesPerMonthController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Max/Month',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Checkboxes
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: isActive,
                            onChanged: (val) => setState(() => isActive = val ?? true),
                            activeColor: NeonTheme.neonGreen,
                          ),
                          Text('Active', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                        ],
                      ),
                      Row(
                        children: [
                          Checkbox(
                            value: isPopular,
                            onChanged: (val) => setState(() => isPopular = val ?? false),
                            activeColor: NeonTheme.neonYellow,
                          ),
                          Text('Popular Plan', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.bgCardLight,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (nameController.text.trim().isEmpty || priceController.text.trim().isEmpty || durationController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name, price, and duration are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'description': descriptionController.text.trim(),
                              'price': double.tryParse(priceController.text.trim()) ?? 0.0,
                              'duration': int.tryParse(durationController.text.trim()) ?? 1,
                              'duration_unit': selectedDurationUnit,
                              'discount': double.tryParse(discountController.text.trim()) ?? 0.0,
                              'max_entries_per_day': int.tryParse(maxEntriesPerDayController.text.trim()) ?? 1,
                              'max_entries_per_week': int.tryParse(maxEntriesPerWeekController.text.trim()) ?? 7,
                              'max_entries_per_month': int.tryParse(maxEntriesPerMonthController.text.trim()) ?? 30,
                              'features': features,
                              'is_active': isActive,
                              'is_popular': isPopular,
                            };
                            
                            if (plan == null) {
                              await api.membershipPlansApi.create(data);
                              Get.snackbar('Success', 'Plan created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.membershipPlansApi.update(plan['id'], data);
                              Get.snackbar('Success', 'Plan updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchPlans();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save plan: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                          } finally {
                            if (mounted) setState(() => isSaving = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: isSaving
                            ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                            : Text(plan == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

