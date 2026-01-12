import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeBirthdayWishesPage extends StatefulWidget {
  const CafeBirthdayWishesPage({super.key});

  @override
  State<CafeBirthdayWishesPage> createState() => _CafeBirthdayWishesPageState();
}

class _CafeBirthdayWishesPageState extends State<CafeBirthdayWishesPage> {
  List<Map<String, dynamic>> _wishes = [];
  List<Map<String, dynamic>> _filteredWishes = [];
  bool _loading = true;
  String _filter = 'today'; // 'today', 'upcoming'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchWishes();
    _searchController.addListener(() {
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchWishes() async {
    setState(() => _loading = true);
    try {
      final response = await api.cafeApi.getBirthdayAnniversaryCalls(params: {'days_ahead': '7'});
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

      setState(() {
        _wishes = wishesList;
        _applyFilters();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wishes: ${e.toString()}');
      setState(() {
        _wishes = [];
        _filteredWishes = [];
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      var filtered = List<Map<String, dynamic>>.from(_wishes);

      // Apply date filter
      if (_filter == 'today') {
        filtered = filtered.where((wish) {
          final daysUntil = wish['days_until'] ?? 999;
          return daysUntil == 0;
        }).toList();
      } else if (_filter == 'upcoming') {
        filtered = filtered.where((wish) {
          final daysUntil = wish['days_until'] ?? 999;
          return daysUntil > 0 && daysUntil <= 7;
        }).toList();
      }

      // Apply search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        filtered = filtered.where((wish) {
          final memberName = '${wish['first_name'] ?? ''} ${wish['last_name'] ?? ''}'.toLowerCase();
          final phone = (wish['phone'] ?? '').toString();
          return memberName.contains(searchLower) || phone.contains(_searchController.text);
        }).toList();
      }

      _filteredWishes = filtered;
    });
  }

  Future<void> _recordCall(String memberId, String eventType) async {
    try {
      await api.cafeApi.recordBirthdayAnniversaryCall({
        'member_id': memberId,
        'event_type': eventType,
      });
      Get.snackbar('Success', 'Call recorded successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
      _fetchWishes();
    } catch (e) {
      Get.snackbar('Error', 'Failed to record call: ${e.toString()}');
    }
  }

  String _getMemberName(Map<String, dynamic> wish) {
    return '${wish['first_name'] ?? ''} ${wish['last_name'] ?? ''}'.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text('Birthday & Anniversary', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
      ),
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
                    // Search and Filters
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCardLight,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: NeonTheme.bgCardLight),
                              ),
                              child: TextField(
                                controller: _searchController,
                                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                                decoration: InputDecoration(
                                  hintText: 'Search member...',
                                  hintStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                                  prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 20.sp),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                                ),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildFilterButton('Today', 'today'),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: _buildFilterButton('Upcoming', 'upcoming'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Wishes List
                    _filteredWishes.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cake_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: 16.h),
                                  Text('No birthdays or anniversaries found', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.textPrimary)),
                                ],
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final wish = _filteredWishes[index];
                                  final memberName = _getMemberName(wish);
                                  final eventType = wish['event_type'] ?? 'birthday';
                                  final daysUntil = wish['days_until'] ?? 999;
                                  final isToday = daysUntil == 0;
                                  final eventDateStr = wish['event_date'] ?? '';
                                  final eventDate = eventDateStr.isNotEmpty ? DateTime.tryParse(eventDateStr) : null;
                                  final phone = wish['phone'] ?? '';
                                  final called = wish['called'] == true || wish['call_recorded'] == true;

                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: PremiumCard(
                                      padding: EdgeInsets.all(16.w),
                                      borderRadius: 15.0,
                                      accentColor: isToday ? NeonTheme.neonYellow : NeonTheme.neonBlue,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.all(10.w),
                                                decoration: BoxDecoration(
                                                  color: (eventType == 'birthday' ? Colors.pink : Colors.purple).withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(10.r),
                                                ),
                                                child: Icon(
                                                  eventType == 'birthday' ? Icons.cake_rounded : Icons.celebration_rounded,
                                                  color: eventType == 'birthday' ? Colors.pink : Colors.purple,
                                                  size: 24.sp,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      memberName,
                                                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      eventType.toUpperCase(),
                                                      style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (isToday)
                                                Container(
                                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                  decoration: BoxDecoration(
                                                    color: NeonTheme.neonYellow.withOpacity(0.3),
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                  child: Text(
                                                    'TODAY!',
                                                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonYellow),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          SizedBox(height: 12.h),
                                          if (eventDate != null) ...[
                                            Row(
                                              children: [
                                                Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  DateFormat('MMM dd, yyyy').format(eventDate),
                                                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 8.h),
                                          ],
                                          if (daysUntil > 0 && daysUntil <= 7) ...[
                                            Text(
                                              'In $daysUntil day${daysUntil == 1 ? '' : 's'}',
                                              style: TextStyle(fontSize: 13.sp, color: NeonTheme.neonYellow, fontWeight: FontWeight.bold),
                                            ),
                                            SizedBox(height: 8.h),
                                          ],
                                          if (phone.isNotEmpty) ...[
                                            Row(
                                              children: [
                                                Icon(Icons.phone_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  phone,
                                                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 12.h),
                                          ],
                                          if (!called)
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: () => _recordCall(wish['id'] ?? wish['_id'], eventType),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: NeonTheme.neonGreen,
                                                  foregroundColor: Colors.black,
                                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                                ),
                                                child: Text('Record Call', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                                              ),
                                            )
                                          else
                                            Container(
                                              width: double.infinity,
                                              padding: EdgeInsets.symmetric(vertical: 12.h),
                                              decoration: BoxDecoration(
                                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                                borderRadius: BorderRadius.circular(12.r),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.check_circle, color: NeonTheme.neonGreen, size: 18.sp),
                                                  SizedBox(width: 6.w),
                                                  Text(
                                                    'Call Recorded',
                                                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                childCount: _filteredWishes.length,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildFilterButton(String label, String value) {
    final isSelected = _filter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = value;
          _applyFilters();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonBlue.withOpacity(0.3) : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonBlue : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : NeonTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
