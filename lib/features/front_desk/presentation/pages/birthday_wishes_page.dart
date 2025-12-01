import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class BirthdayWishesPage extends StatefulWidget {
  const BirthdayWishesPage({super.key});

  @override
  State<BirthdayWishesPage> createState() => _BirthdayWishesPageState();
}

class _BirthdayWishesPageState extends State<BirthdayWishesPage> {
  final ApiService _apiService = ApiService();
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
      final response = await _apiService.get('/front-desk/birthday-wishes', queryParams: {
        'filter': _filter,
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _wishes = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wishes');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendWish(String memberId, String wishType) async {
    try {
      final response = await _apiService.post(
        '/front-desk/birthday-wishes',
        body: {
          'member_id': memberId,
          'wish_type': wishType, // birthday, anniversary
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Wish sent successfully');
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

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Birthday & Anniversary Wishes',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  StatCard(
                    title: 'Today',
                    value: '$todayWishes',
                    icon: Icons.cake,
                    color: AppTheme.warning,
                  ),
                  SizedBox(height: 24.h),

                  // Filter Tabs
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

                  // Wishes List
                  Text(
                    'Wishes',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_wishes.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.cake_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No wishes',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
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
      child: GlassCard(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Text(
          label,
          style: AppTheme.labelLarge.copyWith(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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

    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.warning.withValues(alpha: 0.3),
                      AppTheme.warning.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  wishType == 'anniversary' ? Icons.favorite : Icons.cake,
                  color: AppTheme.warning,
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
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${wish['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (isToday)
                GlassBadge(
                  label: 'Today',
                  variant: BadgeVariant.warning,
                )
              else if (wish['sent'] == true)
                GlassBadge(
                  label: 'Sent',
                  variant: BadgeVariant.success,
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Type', wishType == 'anniversary' ? 'Anniversary' : 'Birthday'),
              _buildInfoItem('Date', wishDate != null
                  ? DateFormat('dd MMM yyyy').format(wishDate)
                  : 'N/A'),
            ],
          ),
          SizedBox(height: 12.h),
          if (wish['sent'] != true)
            GlassButton.primary(
              label: 'Send Wish',
              icon: Icons.send,
              onPressed: () => _sendWish(wish['member_id']?.toString() ?? '', wishType),
              fullWidth: true,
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
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }
}

