import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class TrainerPTSessionsPage extends StatefulWidget {
  const TrainerPTSessionsPage({super.key});

  @override
  State<TrainerPTSessionsPage> createState() => _TrainerPTSessionsPageState();
}

class _TrainerPTSessionsPageState extends State<TrainerPTSessionsPage> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchSessions();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchSessions() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/trainer/pt_sessions');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> sessionsList = [];
      if (data is List) {
        sessionsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (data is Map) {
        final sessionsData = data['data'];
        if (sessionsData is List) {
          sessionsList = (sessionsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _sessions = sessionsList;
      });
    } catch (e) {
      print('❌ Error fetching PT sessions: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch PT sessions. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() => _sessions = []);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredSessions {
    if (_searchQuery.isEmpty) return _sessions;
    final query = _searchQuery.toLowerCase();
    return _sessions.where((session) {
      final memberName = (session['member_name'] ?? '').toString().toLowerCase();
      final date = (session['date'] ?? '').toString().toLowerCase();
      final time = (session['time'] ?? '').toString().toLowerCase();
      final status = (session['status'] ?? '').toString().toLowerCase();
      return memberName.contains(query) || date.contains(query) || time.contains(query) || status.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'My PT Sessions',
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
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search PT sessions...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchSessions,
                    color: NeonTheme.neonGreen,
                    backgroundColor: NeonTheme.bgCard,
                    child: _filteredSessions.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.all(40.w),
                              decoration: NeonTheme.modernCard(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.fitness_center_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: 16.h),
                                  Text(
                                    _searchQuery.isEmpty
                                        ? 'No PT sessions found'
                                        : 'No matching sessions',
                                    style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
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
    final status = session['status']?.toString().toLowerCase() ?? 'scheduled';
    Color badgeColor = NeonTheme.neonBlue;
    if (status == 'completed') {
      badgeColor = NeonTheme.neonGreen;
    } else if (status == 'cancelled') {
      badgeColor = NeonTheme.neonRed;
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
            child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member: ${session['member_name'] ?? 'N/A'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Date: ${session['date'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Time: ${session['time'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(
              status.toUpperCase(),
              style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold),
            ),
            backgroundColor: badgeColor.withOpacity(0.2),
            labelStyle: TextStyle(color: badgeColor),
            side: BorderSide(color: badgeColor.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }
}
