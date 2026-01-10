import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class NutritionistBirthdayWishesPage extends StatefulWidget {
  const NutritionistBirthdayWishesPage({super.key});

  @override
  State<NutritionistBirthdayWishesPage> createState() => _NutritionistBirthdayWishesPageState();
}

class _NutritionistBirthdayWishesPageState extends State<NutritionistBirthdayWishesPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _wishes = [];
  String _filter = 'today';

  @override
  void initState() {
    super.initState();
    _fetchWishes();
  }

  Future<void> _fetchWishes() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/nutritionist/birthday-wishes', queryParams: {
        'filter': _filter,
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _wishes = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wishes');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendWish(String memberId) async {
    try {
      final response = await _apiService.post(
        '/nutritionist/birthday-wishes',
        body: {'member_id': memberId},
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Wish sent');
        _fetchWishes();
      } else {
        Get.snackbar('Error', 'Failed to send wish');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send wish');
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayWishes = _wishes.where((w) {
      final date = w['date'] != null ? DateTime.tryParse(w['date'].toString()) : null;
      return date != null && DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(DateTime.now());
    }).length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchWishes,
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
                                color: NeonTheme.neonYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.cake_rounded,
                                color: NeonTheme.neonYellow,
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
                                    'BIRTHDAY WISHES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Send birthday wishes',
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
                        child: PremiumStatCard(
                          title: 'Today',
                          value: '$todayWishes',
                          icon: Icons.cake_rounded,
                          accentColor: NeonTheme.neonYellow,
                        ),
                      ),
                    ),
                    // Filter Tabs
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterTab('today', 'Today'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('this_month', 'This Month'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('upcoming', 'Upcoming'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Wishes List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'WISHES',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Wishes List
                    _wishes.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonYellow,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.cake_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No wishes',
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
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildWishCard(_wishes[index]),
                                );
                              },
                              childCount: _wishes.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = filter;
          _fetchWishes();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? NeonTheme.neonYellow.withOpacity(0.2)
              : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? NeonTheme.neonYellow
                : NeonTheme.bgCardLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? NeonTheme.neonYellow : NeonTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildWishCard(Map<String, dynamic> wish) {
    final wishDate = wish['date'] != null ? DateTime.tryParse(wish['date'].toString()) : null;
    final isToday = wishDate != null && DateFormat('yyyy-MM-dd').format(wishDate) == DateFormat('yyyy-MM-dd').format(DateTime.now());
    final dateStr = wishDate != null
        ? DateFormat('dd MMM yyyy').format(wishDate)
        : 'N/A';
    final subtitle = '${wish['member_name'] ?? 'Unknown'} • $dateStr';
    final sent = wish['sent'] == true || wish['status'] == 'sent';

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: isToday ? NeonTheme.neonYellow : NeonTheme.neonBlue,
      enableGlow: isToday,
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              color: (isToday ? NeonTheme.neonYellow : NeonTheme.neonBlue).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cake_rounded,
              color: isToday ? NeonTheme.neonYellow : NeonTheme.neonBlue,
              size: 28.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wish['member_name'] ?? 'Unknown Member',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!sent)
            ElevatedButton(
              onPressed: () => _sendWish(wish['member_id']?.toString() ?? ''),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text('Send', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: NeonTheme.neonGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, size: 16.sp, color: NeonTheme.neonGreen),
                  SizedBox(width: 4.w),
                  Text(
                    'Sent',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonGreen,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

