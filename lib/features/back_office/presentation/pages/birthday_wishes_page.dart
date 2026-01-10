import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class BackOfficeBirthdayWishesPage extends StatefulWidget {
  const BackOfficeBirthdayWishesPage({super.key});

  @override
  State<BackOfficeBirthdayWishesPage> createState() => _BackOfficeBirthdayWishesPageState();
}

class _BackOfficeBirthdayWishesPageState extends State<BackOfficeBirthdayWishesPage> {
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
      final apiService = api.ApiService();
      final response = await apiService.get('/back-office/birthday-wishes', queryParams: {
        'filter': _filter,
      });
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> wishesList = [];
      if (data is Map) {
        final wishesData = data['data'];
        if (wishesData is List) {
          wishesList = (wishesData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        wishesList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _wishes = wishesList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wishes');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendWish(String memberId) async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/back-office/birthday-wishes',
        body: {'member_id': memberId},
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Wish sent', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
        _fetchWishes();
      } else {
        Get.snackbar('Error', 'Failed to send wish');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send wish');
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.statCard(color),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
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
    final todayWishes = _wishes.where((w) {
      final date = w['date'] != null ? DateTime.tryParse(w['date'].toString()) : null;
      return date != null && DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(DateTime.now());
    }).length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Birthday & Anniversary Wishes',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchWishes,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatCard(
                      title: 'Today',
                      value: '$todayWishes',
                      icon: Icons.cake_rounded,
                      color: NeonTheme.neonYellow,
                    ),
                    SizedBox(height: 24.h),
                    SingleChildScrollView(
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
                    SizedBox(height: 24.h),
                    Text(
                      'Wishes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_wishes.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.cake_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No wishes',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._wishes.map((wish) => _buildWishCard(wish)),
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: NeonTheme.pillButton(
          color: NeonTheme.neonYellow,
          isActive: isSelected,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildWishCard(Map<String, dynamic> wish) {
    final wishDate = wish['date'] != null ? DateTime.tryParse(wish['date'].toString()) : null;
    final isToday = wishDate != null && DateFormat('yyyy-MM-dd').format(wishDate) == DateFormat('yyyy-MM-dd').format(DateTime.now());
    final wishType = wish['wish_type'] ?? 'birthday';
    final accentColor = wishType == 'anniversary' ? NeonTheme.neonPink : NeonTheme.neonYellow;

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: accentColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(accentColor),
                child: Icon(
                  wishType == 'anniversary' ? Icons.favorite_rounded : Icons.cake_rounded,
                  color: accentColor,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wish['member_name'] ?? 'Unknown Member',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${wish['member_id'] ?? 'N/A'}',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (isToday)
                Chip(
                  label: Text('Today', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
                  backgroundColor: NeonTheme.neonYellow.withOpacity(0.2),
                  labelStyle: TextStyle(color: NeonTheme.neonYellow),
                  side: BorderSide(color: NeonTheme.neonYellow.withOpacity(0.5)),
                )
              else if (wish['sent'] == true)
                Chip(
                  label: Text('Sent', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
                  backgroundColor: NeonTheme.neonGreen.withOpacity(0.2),
                  labelStyle: TextStyle(color: NeonTheme.neonGreen),
                  side: BorderSide(color: NeonTheme.neonGreen.withOpacity(0.5)),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildInfoItem('Type', wishType == 'anniversary' ? 'Anniversary' : 'Birthday'),
              ),
              Expanded(
                child: _buildInfoItem('Date', wishDate != null
                    ? DateFormat('dd MMM yyyy').format(wishDate)
                    : 'N/A'),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (wish['sent'] != true)
            ElevatedButton.icon(
              onPressed: () => _sendWish(wish['member_id']?.toString() ?? ''),
              icon: Icon(Icons.send_rounded, size: 18.sp),
              label: Text('Send Wish', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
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
            fontSize: 13.sp,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

