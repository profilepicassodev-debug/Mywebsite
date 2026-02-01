import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class FrontDeskClassesPage extends StatefulWidget {
  const FrontDeskClassesPage({super.key});

  @override
  State<FrontDeskClassesPage> createState() => _FrontDeskClassesPageState();
}

class _FrontDeskClassesPageState extends State<FrontDeskClassesPage> {
  List<Map<String, dynamic>> _classes = [];
  List<Map<String, dynamic>> _filteredClasses = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchClasses() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching classes...');
      // Backend: GET /crossfit_studio/classes
      final response = await api.ApiService().get('/crossfit_studio/classes');
      final data = api.ApiService().handleResponse(response);
      print('✅ Classes response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> classesList = [];
      if (data is List) {
        classesList = (data as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (data is Map) {
        final listData = data['data'];
        if (listData is List) {
          classesList = (listData as List).map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Parsed ${classesList.length} classes');
      setState(() {
        _classes = classesList;
        _filteredClasses = classesList;
      });
    } catch (e) {
      print('❌ Error fetching classes: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch classes. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() {
        _classes = [];
        _filteredClasses = [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredClasses = _classes;
      } else {
        _filteredClasses = _classes.where((classItem) {
          final name = (classItem['name'] ?? '').toString().toLowerCase();
          final instructor = (classItem['instructor'] ?? classItem['instructor_name'] ?? '').toString().toLowerCase();
          final time = (classItem['time'] ?? classItem['start_time'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || instructor.contains(searchLower) || time.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _fetchClasses,
                color: NeonTheme.neonPurple,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.fitness_center_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'CLASSES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage gym classes',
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
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search classes...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Classes List
                    _filteredClasses.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonOrange,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No classes found',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Pull down to refresh',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: NeonTheme.textTertiary,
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
                                  child: _buildClassCard(_filteredClasses[index]),
                                );
                              },
                              childCount: _filteredClasses.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classItem) {
    final name = classItem['name'] ?? 'Unknown';
    final instructor = classItem['instructor'] ?? classItem['instructor_name'] ?? 'N/A';
    final time = classItem['time'] ?? classItem['start_time'] ?? 'N/A';
    final duration = classItem['duration'] ?? classItem['end_time'] ?? '';
    final subtitle = instructor != 'N/A' ? 'Instructor: $instructor' : time;

    return PremiumListCard(
      title: name,
      subtitle: subtitle,
      trailing: time,
      leadingIcon: Icons.fitness_center_rounded,
      accentColor: NeonTheme.neonOrange,
      padding: EdgeInsets.all(20.w),
    );
  }
}
