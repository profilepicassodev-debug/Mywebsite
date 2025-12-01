import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class TrainerPublicProfilePage extends StatefulWidget {
  const TrainerPublicProfilePage({super.key});

  @override
  State<TrainerPublicProfilePage> createState() => _TrainerPublicProfilePageState();
}

class _TrainerPublicProfilePageState extends State<TrainerPublicProfilePage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _trainers = [];
  Map<String, dynamic>? _selectedTrainer;

  @override
  void initState() {
    super.initState();
    _fetchTrainers();
  }

  Future<void> _fetchTrainers() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/staff');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final allStaff = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        setState(() {
          _trainers = allStaff.where((staff) =>
            staff['role']?.toString().toLowerCase().contains('trainer') == true ||
            staff['department']?.toString().toLowerCase() == 'fitness'
          ).toList();
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch trainers');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Trainer Profiles',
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
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Row(
              children: [
                // Trainers List
                Expanded(
                  flex: 1,
                  child: GlassCard.strong(
                    margin: EdgeInsets.all(16.w),
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All Trainers',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Expanded(
                          child: _trainers.isEmpty
                              ? Center(
                                  child: Text(
                                    'No trainers found',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.mediumGray,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _trainers.length,
                                  itemBuilder: (context, index) {
                                    final trainer = _trainers[index];
                                    final isSelected = _selectedTrainer != null &&
                                        (_selectedTrainer!['id'] ?? _selectedTrainer!['_id']) ==
                                            (trainer['id'] ?? trainer['_id']);
                                    return GestureDetector(
                                      onTap: () => setState(() => _selectedTrainer = trainer),
                                      child: GlassCard(
                                        padding: EdgeInsets.all(12.w),
                                        margin: EdgeInsets.only(bottom: 8.h),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppTheme.primaryBlue.withValues(alpha: 0.3),
                                                    AppTheme.primaryBlue.withValues(alpha: 0.1),
                                                  ],
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(Icons.person, color: AppTheme.primaryBlue, size: 20.sp),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    trainer['name'] ?? 'Unknown',
                                                    style: AppTheme.bodyMedium.copyWith(
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 14.sp,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  Text(
                                                    trainer['position'] ?? trainer['role'] ?? 'Trainer',
                                                    style: AppTheme.bodySmall.copyWith(
                                                      color: AppTheme.mediumGray,
                                                      fontSize: 12.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Trainer Details
                Expanded(
                  flex: 2,
                  child: _selectedTrainer == null
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            margin: EdgeInsets.all(16.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_outline, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'Select a trainer to view profile',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassCard.strong(
                                padding: EdgeInsets.all(20.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 80.w,
                                          height: 80.w,
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.primaryGradient,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(Icons.person, color: AppTheme.pureWhite, size: 40.sp),
                                        ),
                                        SizedBox(width: 16.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _selectedTrainer!['name'] ?? 'Unknown',
                                                style: AppTheme.headlineSmall.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 24.sp,
                                                ),
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                _selectedTrainer!['position'] ?? _selectedTrainer!['role'] ?? 'Trainer',
                                                style: AppTheme.bodyMedium.copyWith(
                                                  color: AppTheme.darkGray,
                                                  fontSize: 14.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 24.h),
                                    _buildInfoRow('Email', _selectedTrainer!['email'] ?? 'N/A', Icons.email),
                                    SizedBox(height: 12.h),
                                    _buildInfoRow('Phone', _selectedTrainer!['phone'] ?? 'N/A', Icons.phone),
                                    SizedBox(height: 12.h),
                                    _buildInfoRow('Shift Timings', _getShiftTimings(_selectedTrainer!), Icons.access_time),
                                    SizedBox(height: 12.h),
                                    _buildInfoRow('Experience', _selectedTrainer!['experience'] ?? 'N/A', Icons.work),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  String _getShiftTimings(Map<String, dynamic> trainer) {
    if (trainer['shift_timings'] != null) {
      return trainer['shift_timings'].toString();
    }
    if (trainer['shift_start'] != null && trainer['shift_end'] != null) {
      return '${trainer['shift_start']} - ${trainer['shift_end']}';
    }
    return 'Not specified';
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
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
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

