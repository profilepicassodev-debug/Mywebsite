import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';

class WorkoutCardDetailPage extends StatefulWidget {
  const WorkoutCardDetailPage({super.key});

  @override
  State<WorkoutCardDetailPage> createState() => _WorkoutCardDetailPageState();
}

class _WorkoutCardDetailPageState extends State<WorkoutCardDetailPage> {
  final RxMap<String, dynamic> _card = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;
  final RxList<dynamic> _sessions = <dynamic>[].obs;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args != null) {
      if (args is Map) {
        _card.value = Map<String, dynamic>.from(args);
      } else if (args is String) {
        // If only ID is passed, fetch the card
        _fetchCardDetails(args);
        return;
      }
      _fetchSessions();
    } else {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchCardDetails(String cardId) async {
    try {
      final response = await api.frontDeskApi.getWorkoutCardById(cardId);
      _card.value = response;
      _fetchSessions();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch workout card details');
      _isLoading.value = false;
    }
  }

  Future<void> _fetchSessions() async {
    try {
      final cardId = _card['id'];
      if (cardId == null) {
        _isLoading.value = false;
        return;
      }

      final response = await api.attendanceApi.getAll(
        params: {'workout_card_id': cardId.toString()},
      );
      
      List<dynamic> sessionsList = [];
      if (response is List) {
        sessionsList = (response as List).map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final data = (response as Map<String, dynamic>)['data'];
        if (data != null && data is List) {
          sessionsList = (data as List).map((e) => e as Map<String, dynamic>).toList();
        }
      }
      _sessions.value = sessionsList;
    } catch (e) {
      _sessions.value = [];
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Workout Card Details',
          style: NeonTheme.titleLarge.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        final cardName = _card['card_name'] ?? _card['name'] ?? 'Workout Card';
        final status = (_card['status'] ?? 'active').toString().toLowerCase();
        final issueDate = _card['issue_date'] ?? _card['created_at'];
        final expiryDate = _card['expiry_date'] ?? _card['expiry'];
        final sessionsUsed = (_card['sessions_used'] ?? 0) as num;
        final totalSessions = (_card['total_sessions'] ?? 0) as num;
        final progress = totalSessions > 0 ? (sessionsUsed.toDouble() / totalSessions.toDouble()) : 0.0;

        Color statusColor = NeonTheme.neonGreen;
        if (status == 'expired' || status == 'completed') {
          statusColor = NeonTheme.textTertiary;
        } else if (status == 'pending') {
          statusColor = NeonTheme.neonYellow;
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header with Image
            SliverAppBar(
              expandedHeight: 200.h,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/man-training-gym.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: NeonTheme.bgCard);
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.black.withOpacity(0.9),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cardName,
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(color: statusColor, width: 1),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: NeonTheme.labelMedium.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Card
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(
                        accentColor: statusColor,
                        borderRadius: 20,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sessions Used',
                                    style: NeonTheme.bodyMedium.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    '$sessionsUsed / $totalSessions',
                                    style: NeonTheme.headlineMedium.copyWith(
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w900,
                                      color: statusColor,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Progress',
                                    style: NeonTheme.bodyMedium.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    '${(progress * 100).toStringAsFixed(0)}%',
                                    style: NeonTheme.headlineMedium.copyWith(
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w900,
                                      color: statusColor,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(100.r),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12.h,
                              backgroundColor: NeonTheme.bgCardLight,
                              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Card Information
                    Text(
                      'Card Information',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.calendar_today_rounded, 'Issue Date', issueDate != null ? _formatDate(issueDate.toString()) : 'N/A', NeonTheme.neonBlue),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.event_rounded, 'Expiry Date', expiryDate != null ? _formatDate(expiryDate.toString()) : 'N/A', NeonTheme.neonOrange),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.fitness_center_rounded, 'Total Sessions', totalSessions.toString(), NeonTheme.neonPink),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.check_circle_rounded, 'Sessions Used', sessionsUsed.toString(), NeonTheme.neonGreen),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.timer_rounded, 'Sessions Remaining', (totalSessions.toInt() - sessionsUsed.toInt()).toString(), NeonTheme.neonYellow),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Session History
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Session History',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          '${_sessions.length} sessions',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    
                    Obx(() {
                      if (_sessions.isEmpty) {
                        return _buildEmptyState('No session history', 'Your workout sessions will appear here');
                      }
                      return Column(
                        children: _sessions.map((session) => Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildSessionCard(session),
                        )).toList(),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, size: 20.sp, color: color),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(dynamic session) {
    final date = session['check_in_time'] ?? session['created_at'] ?? session['date'];
    final checkIn = session['check_in_time'];
    final checkOut = session['check_out_time'];
    
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(
        borderRadius: 16,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: NeonTheme.neonGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(date?.toString() ?? ''),
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(Icons.login_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 6.w),
                    Text(
                      'In: ${_formatTime(checkIn?.toString() ?? '')}',
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                    if (checkOut != null) ...[
                      SizedBox(width: 16.w),
                      Icon(Icons.logout_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 6.w),
                      Text(
                        'Out: ${_formatTime(checkOut.toString())}',
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      padding: EdgeInsets.all(40.w),
      decoration: NeonTheme.modernCard(),
      child: Column(
        children: [
          Icon(Icons.history_rounded, size: 64.sp, color: NeonTheme.textTertiary),
          SizedBox(height: 16.h),
          Text(
            title,
            style: NeonTheme.headlineSmall.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            subtitle,
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: NeonTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(String timeString) {
    if (timeString.isEmpty) return 'N/A';
    try {
      return DateFormat('hh:mm a').format(DateTime.parse(timeString));
    } catch (e) {
      return timeString;
    }
  }
}
