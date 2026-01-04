import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class BCCounsellingPage extends StatefulWidget {
  const BCCounsellingPage({super.key});

  @override
  State<BCCounsellingPage> createState() => _BCCounsellingPageState();
}

class _BCCounsellingPageState extends State<BCCounsellingPage> {
  List<Map<String, dynamic>> _bcSessions = [];
  List<Map<String, dynamic>> _filteredSessions = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchBCSessions();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchBCSessions() async {
    setState(() => _loading = true);
    try {
      final response = await api.nutritionistApi.getBCReports();
      List<Map<String, dynamic>> sessionsList = [];
      if (response is List) {
        sessionsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          sessionsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _bcSessions = sessionsList;
        _filteredSessions = sessionsList;
      });
    } catch (e) {
      print('❌ Error fetching BC sessions: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch BC sessions. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _bcSessions = [];
          _filteredSessions = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSessions = _bcSessions;
      } else {
        _filteredSessions = _bcSessions.where((session) {
          final memberName = (session['member_name'] ?? '').toString().toLowerCase();
          final date = (session['date'] ?? session['created_at'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || date.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'BC Counselling',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search sessions...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredSessions.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.analytics_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No BC sessions found',
                                  style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchBCSessions,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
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
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  NeonTheme.neonBlue.withOpacity(0.3),
                  NeonTheme.neonBlue.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.analytics_rounded, color: NeonTheme.neonBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member: ${session['member_name'] ?? session['name'] ?? 'N/A'}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Date: ${session['date'] ?? session['created_at'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Body Fat: ${session['body_fat'] ?? session['body_fat_percentage'] ?? 'N/A'}%',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: NeonTheme.neonBlue, size: 24.sp),
        ],
      ),
    );
  }
}
