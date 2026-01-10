import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchSessions,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.fitness_center_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'MY PT SESSIONS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View your training sessions',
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
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search PT sessions...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Sessions List
                    _filteredSessions.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        _searchQuery.isEmpty
                                            ? 'No PT sessions found'
                                            : 'No matching sessions',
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
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildSessionCard(_filteredSessions[index]),
                                );
                              },
                              childCount: _filteredSessions.length,
                            ),
                          ),
                  ],
                ),
              ),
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

    return PremiumListCard(
      title: session['member_name'] ?? 'N/A',
      subtitle: 'Date: ${session['date'] ?? 'N/A'} • Time: ${session['time'] ?? 'N/A'}',
      trailing: status.toUpperCase(),
      leadingIcon: Icons.fitness_center_rounded,
      accentColor: badgeColor,
      padding: EdgeInsets.all(20.w),
    );
  }
}
