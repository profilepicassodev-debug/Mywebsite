import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class BCCounsellingPage extends StatefulWidget {
  const BCCounsellingPage({super.key});

  @override
  State<BCCounsellingPage> createState() => _BCCounsellingPageState();
}

class _BCCounsellingPageState extends State<BCCounsellingPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _bcSessions = [];
  List<Map<String, dynamic>> _filteredSessions = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchBCSessions();
  }

  Future<void> _fetchBCSessions() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/nutritionist/bc_counselling');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final sessionsList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _bcSessions = sessionsList;
          _filteredSessions = sessionsList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch BC sessions');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSessions = _bcSessions;
      } else {
        _filteredSessions = _bcSessions.where((session) {
          final memberName = (session['member_name'] ?? '').toString().toLowerCase();
          final date = (session['date'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || date.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'BC Counselling',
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
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search sessions...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredSessions.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.analytics_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No BC sessions found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchBCSessions,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredSessions.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildSessionCard(_filteredSessions[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withValues(alpha: 0.3),
                  AppTheme.primaryBlue.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.analytics, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member: ${session['member_name'] ?? 'N/A'}',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Date: ${session['date'] ?? 'N/A'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Body Fat: ${session['body_fat'] ?? 'N/A'}%',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward, color: AppTheme.primaryBlue, size: 24.sp),
        ],
      ),
    );
  }
}
