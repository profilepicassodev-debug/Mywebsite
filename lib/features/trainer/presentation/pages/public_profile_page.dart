import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Trainer Profiles',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Row(
              children: [
                // Trainers List
                Expanded(
                  flex: 1,
                  child: Container(
                    margin: EdgeInsets.all(16.w),
                    padding: EdgeInsets.all(16.w),
                    decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All Trainers',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Expanded(
                          child: _trainers.isEmpty
                              ? Center(
                                  child: Text(
                                    'No trainers found',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: NeonTheme.textSecondary,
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
                                      child: Container(
                                        padding: EdgeInsets.all(12.w),
                                        margin: EdgeInsets.only(bottom: 8.h),
                                        decoration: NeonTheme.modernCard(
                                          accentColor: isSelected ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
                                              child: Icon(Icons.person_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    trainer['name'] ?? 'Unknown',
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14.sp,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  Text(
                                                    trainer['position'] ?? trainer['role'] ?? 'Trainer',
                                                    style: TextStyle(
                                                      color: NeonTheme.textSecondary,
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
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            margin: EdgeInsets.all(16.w),
                            decoration: NeonTheme.modernCard(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'Select a trainer to view profile',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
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
                              Container(
                                padding: EdgeInsets.all(20.w),
                                decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 80.w,
                                          height: 80.w,
                                          decoration: NeonTheme.iconContainer(NeonTheme.neonPurple),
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

