import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';

class TrainerPublicProfilePage extends StatefulWidget {
  const TrainerPublicProfilePage({super.key});

  @override
  State<TrainerPublicProfilePage> createState() => _TrainerPublicProfilePageState();
}

class _TrainerPublicProfilePageState extends State<TrainerPublicProfilePage> {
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
      final response = await api.staffApi.getAll();
      List<Map<String, dynamic>> allStaff = [];
      if (response is List) {
        allStaff = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          allStaff = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _trainers = allStaff.where((staff) =>
          staff['role']?.toString().toLowerCase().contains('trainer') == true ||
          staff['department']?.toString().toLowerCase() == 'fitness'
        ).toList();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch trainers');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : Row(
                children: [
                  // Trainers List
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.neonGreen.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.people_rounded,
                                  color: NeonTheme.neonGreen,
                                  size: 28.sp,
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TRAINER PROFILES',
                                      style: NeonTheme.headlineSmall.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'View trainer information',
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
                          SizedBox(height: 20.h),
                          // Trainers List
                          Expanded(
                            child: _trainers.isEmpty
                                ? Center(
                                    child: PremiumCard(
                                      padding: EdgeInsets.all(40.w),
                                      borderRadius: 20.0,
                                      accentColor: NeonTheme.neonGreen,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.people_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                          SizedBox(height: 20.h),
                                          Text(
                                            'No trainers found',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                              color: NeonTheme.textSecondary,
                                            ),
                                          ),
                                        ],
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
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 12.h),
                                        child: PremiumListCard(
                                          title: trainer['name'] ?? 'Unknown',
                                          subtitle: trainer['position'] ?? trainer['role'] ?? 'Trainer',
                                          leadingIcon: Icons.person_rounded,
                                          accentColor: isSelected ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                                          onTap: () => setState(() => _selectedTrainer = trainer),
                                          padding: EdgeInsets.all(20.w),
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
                            child: Container(
                              padding: EdgeInsets.all(40.w),
                              margin: EdgeInsets.all(20.w),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonGreen,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'Select a trainer to view profile',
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
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.all(20.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(20.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonPurple,
                              enableGlow: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 80.w,
                                        height: 80.w,
                                        decoration: BoxDecoration(
                                          color: NeonTheme.neonPurple.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(16.r),
                                        ),
                                        child: Icon(Icons.person_rounded, color: NeonTheme.neonPurple, size: 40.sp),
                                      ),
                                      SizedBox(width: 16.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _selectedTrainer!['name'] ?? 'Unknown',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 24.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              _selectedTrainer!['position'] ?? _selectedTrainer!['role'] ?? 'Trainer',
                                              style: TextStyle(
                                                color: NeonTheme.textSecondary,
                                                fontSize: 14.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24.h),
                                  _buildInfoRow('Email', _selectedTrainer!['email'] ?? 'N/A', Icons.email_rounded),
                                  SizedBox(height: 12.h),
                                  _buildInfoRow('Phone', _selectedTrainer!['phone'] ?? 'N/A', Icons.phone_rounded),
                                  SizedBox(height: 12.h),
                                  _buildInfoRow('Shift Timings', _getShiftTimings(_selectedTrainer!), Icons.access_time_rounded),
                                  SizedBox(height: 12.h),
                                  _buildInfoRow('Experience', _selectedTrainer!['experience'] ?? 'N/A', Icons.work_rounded),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
        ),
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
        Icon(icon, color: NeonTheme.neonPurple, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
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
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

