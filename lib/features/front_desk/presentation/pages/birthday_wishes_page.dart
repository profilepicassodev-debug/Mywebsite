import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class BirthdayWishesPage extends StatefulWidget {
  const BirthdayWishesPage({super.key});

  @override
  State<BirthdayWishesPage> createState() => _BirthdayWishesPageState();
}

class _BirthdayWishesPageState extends State<BirthdayWishesPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _wishes = [];
  String _filter = 'today'; // today, this_month, upcoming

  @override
  void initState() {
    super.initState();
    _fetchWishes();
  }

  Future<void> _fetchWishes() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching birthday wishes (filter: $_filter)...');
      // Backend: GET /back_office/birthdays_anniversaries?days_ahead=
      final daysAhead = _filter == 'today' ? '0' : (_filter == 'this_month' ? '30' : '7');
      final response = await api.ApiService().get('/back_office/birthdays_anniversaries', queryParams: {
        'days_ahead': daysAhead,
      });
      final data = api.ApiService().handleResponse(response);
      print('✅ Birthday wishes response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> wishesList = [];
      if (data is List) {
        wishesList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          wishesList = List<Map<String, dynamic>>.from((listData as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      // Normalize backend members to the UI structure this page expects.
      // backend item includes: id, first_name/last_name, birthday/anniversary, event_type, days_until, ...
      final normalized = wishesList.map((m) {
        final eventType = (m['event_type'] ?? 'birthday').toString();
        final dateValue = eventType == 'anniversary' ? m['anniversary'] : m['birthday'];
        return <String, dynamic>{
          ...m,
          'member_id': m['id'],
          'wish_type': eventType,
          'date': dateValue,
          'name': (m['name'] ??
                  ('${m['first_name'] ?? ''} ${m['last_name'] ?? ''}'.trim()))
              .toString(),
        };
      }).toList();

      print('✅ Parsed ${normalized.length} wishes');
      setState(() {
        _wishes = normalized;
      });
    } catch (e) {
      print('❌ Error fetching wishes: $e');
      Get.snackbar('Error', 'Failed to fetch wishes: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendWish(String memberId, String wishType) async {
    try {
      // Backend currently supports birthday wishes via WhatsApp only.
      if (wishType.toLowerCase() != 'birthday') {
        Get.snackbar('Info', 'Only birthday wishes are supported right now');
        return;
      }

      await api.ApiService().post(
        '/front_desk/whatsapp/birthday',
        queryParams: {'member_id': memberId},
      );
      Get.snackbar('Success', 'Birthday wish sent successfully!');
      _fetchWishes();
    } catch (e) {
      Get.snackbar('Error', 'Failed to send wish: ${e.toString()}');
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(date.toString());
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return date.toString();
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
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPink))
            : RefreshIndicator(
                onRefresh: _fetchWishes,
                color: NeonTheme.neonPink,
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
                                Icons.cake_rounded,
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
                                    'BIRTHDAY & ANNIVERSARY',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Celebrate with members',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonPink),
                              onPressed: _fetchWishes,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Today's Count Card
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Today\'s Celebrations',
                          value: '$todayWishes',
                          icon: Icons.cake_rounded,
                          accentColor: NeonTheme.neonPink,
                        ),
                      ),
                    ),
                    // Filter Tabs
                    SliverToBoxAdapter(
                      child: Container(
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
                    // Wishes List
                    _wishes.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonPink,
                                child: Column(
                                  children: [
                                    Icon(Icons.celebration_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No celebrations found',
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
        setState(() => _filter = filter);
        _fetchWishes();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonPink : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonPink : NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildWishCard(Map<String, dynamic> wish) {
    final name = wish['member_name'] ?? wish['name'] ?? 'Unknown';
    final type = (wish['type'] ?? wish['wish_type'] ?? 'birthday').toString();
    final date = _formatDate(wish['date'] ?? wish['birthday'] ?? wish['anniversary']);
    final sent = wish['sent'] ?? false;
    final memberId = wish['member_id'] ?? wish['id'] ?? '';

    // Get initials for avatar
    final initials = name.isNotEmpty
        ? name.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    final isBirthday = type.toLowerCase() == 'birthday';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isBirthday ? NeonTheme.neonPink.withOpacity(0.2) : NeonTheme.neonPurple.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: isBirthday ? NeonTheme.neonPink.withOpacity(0.15) : NeonTheme.neonPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(
                color: isBirthday ? NeonTheme.neonPink.withOpacity(0.3) : NeonTheme.neonPurple.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(
              isBirthday ? Icons.cake_rounded : Icons.favorite_rounded,
              color: isBirthday ? NeonTheme.neonPink : NeonTheme.neonPurple,
              size: 28.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      isBirthday ? Icons.cake_outlined : Icons.favorite_outline,
                      size: 14.sp,
                      color: NeonTheme.textSecondary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      type.toUpperCase(),
                      style: TextStyle(fontSize: 12.sp, color: isBirthday ? NeonTheme.neonPink : NeonTheme.neonPurple, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(width: 12.w),
                    Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Text(
                      date,
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!sent)
            ElevatedButton(
              onPressed: () => _sendWish(memberId.toString(), type),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonPink,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                minimumSize: Size(0, 0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.send_rounded, size: 16.sp),
                  SizedBox(width: 4.w),
                  Text('Send', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: NeonTheme.neonGreen.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, size: 16.sp, color: NeonTheme.neonGreen),
                  SizedBox(width: 4.w),
                  Text('Sent', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
