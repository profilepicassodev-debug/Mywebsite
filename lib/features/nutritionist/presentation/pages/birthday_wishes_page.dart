import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;
import 'package:intl/intl.dart';

class NutritionistBirthdayWishesPage extends StatefulWidget {
  const NutritionistBirthdayWishesPage({super.key});

  @override
  State<NutritionistBirthdayWishesPage> createState() => _NutritionistBirthdayWishesPageState();
}

class _NutritionistBirthdayWishesPageState extends State<NutritionistBirthdayWishesPage> {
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
      final response = await api.nutritionistApi.getBirthdayAnniversaryCalls(params: {'days_ahead': '7'});
      List<Map<String, dynamic>> wishesList = [];
      if (response is List) {
        wishesList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          wishesList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      // Filter based on _filter
      final today = DateTime.now();
      if (_filter == 'today') {
        wishesList = wishesList.where((w) {
          final daysUntil = w['days_until'] ?? 999;
          return daysUntil == 0;
        }).toList();
      } else if (_filter == 'upcoming') {
        wishesList = wishesList.where((w) {
          final daysUntil = w['days_until'] ?? 999;
          return daysUntil > 0 && daysUntil <= 7;
        }).toList();
      }

      setState(() {
        _wishes = wishesList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wishes: ${e.toString()}');
      setState(() => _wishes = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendWish(String memberId, String eventType) async {
    try {
      await api.nutritionistApi.recordBirthdayAnniversaryCall({
        'member_id': memberId,
        'event_type': eventType,
      });
      Get.snackbar('Success', 'Call recorded successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
      _fetchWishes();
    } catch (e) {
      Get.snackbar('Error', 'Failed to record call: ${e.toString()}');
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
    final eventType = wish['event_type'] ?? 'birthday';
    final daysUntil = wish['days_until'] ?? 999;
    final isToday = daysUntil == 0;
    final eventDateStr = wish['event_date'] ?? '';
    final eventDate = eventDateStr.isNotEmpty ? DateTime.tryParse(eventDateStr) : null;
    final dateStr = eventDate != null
        ? DateFormat('dd MMM yyyy').format(eventDate)
        : 'N/A';
    final memberName = '${wish['first_name'] ?? ''} ${wish['last_name'] ?? ''}'.trim();
    final memberNameDisplay = memberName.isNotEmpty ? memberName : 'Unknown Member';
    final phone = wish['phone'] ?? '';
    final called = wish['called'] == true || wish['call_recorded'] == true;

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
              eventType == 'birthday' ? Icons.cake_rounded : Icons.celebration_rounded,
              color: isToday ? NeonTheme.neonYellow : NeonTheme.neonBlue,
              size: 28.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        memberNameDisplay,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: eventType == 'birthday' ? Colors.pink.withOpacity(0.2) : Colors.purple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        eventType == 'birthday' ? 'Birthday' : 'Anniversary',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                if (daysUntil > 0) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'In $daysUntil day${daysUntil == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: NeonTheme.neonYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else if (isToday) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Today!',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: NeonTheme.neonYellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                if (phone.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Phone: $phone',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (!called)
            ElevatedButton(
              onPressed: () => _sendWish(wish['id'] ?? wish['_id'], eventType),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(
                'Call',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: NeonTheme.neonGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: NeonTheme.neonGreen, size: 18.sp),
                  SizedBox(width: 4.w),
                  Text(
                    'Called',
                    style: TextStyle(fontSize: 12.sp, color: NeonTheme.neonGreen, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

