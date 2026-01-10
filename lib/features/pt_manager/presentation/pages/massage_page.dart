import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MassagePage extends StatefulWidget {
  const MassagePage({super.key});

  @override
  State<MassagePage> createState() => _MassagePageState();
}

class _MassagePageState extends State<MassagePage> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late TabController _tabController;
  List<Map<String, dynamic>> _therapists = [];
  List<Map<String, dynamic>> _filteredTherapists = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchTherapists();
  }

  Future<void> _fetchTherapists() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/pt_manager/massage_therapists');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final therapistsList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _therapists = therapistsList;
          _filteredTherapists = therapistsList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch therapists');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredTherapists = _therapists;
      } else {
        _filteredTherapists = _therapists.where((therapist) {
          final name = (therapist['name'] ?? '').toString().toLowerCase();
          final specialization = (therapist['specialization'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || specialization.contains(searchLower);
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
            ? Center(
                child: CircularProgressIndicator(
                  color: NeonTheme.neonPink,
                ),
              )
            : Column(
                children: [
                  // Aesthetic Header - Full Width (Member Design System Style)
                  Container(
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
                            Icons.spa_rounded,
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
                                'MASSAGE MANAGEMENT',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Manage massage therapists and appointments',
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
                  // Tab Bar
                  Container(
                    margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: NeonTheme.bgCardLight),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: Colors.white,
                      unselectedLabelColor: NeonTheme.textSecondary,
                      indicator: BoxDecoration(
                        color: NeonTheme.neonPink,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: [
                        Tab(text: 'Therapists'),
                        Tab(text: 'Appointments'),
                        Tab(text: 'Feedback'),
                      ],
                    ),
                  ),
                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Therapists Tab
                        Column(
                          children: [
                            // Search Section
                            Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: NeonTheme.bgCardLight),
                                ),
                                child: TextField(
                                  onChanged: _onSearchChanged,
                                  style: NeonTheme.bodyMedium,
                                  decoration: InputDecoration(
                                    hintText: 'Search therapists...',
                                    hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonPink, size: 22.sp),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                                  ),
                                ),
                              ),
                            ),
                            // Therapists List
                            Expanded(
                              child: _filteredTherapists.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(40.w),
                                        child: PremiumCard(
                                          padding: EdgeInsets.all(40.w),
                                          borderRadius: 20.0,
                                          accentColor: NeonTheme.neonPink,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.spa_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                              SizedBox(height: 20.h),
                                              Text(
                                                'No therapists found',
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
                                  : RefreshIndicator(
                                      onRefresh: _fetchTherapists,
                                      color: NeonTheme.neonPink,
                                      backgroundColor: NeonTheme.bgCard,
                                      child: ListView.builder(
                                        itemCount: _filteredTherapists.length,
                                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: EdgeInsets.only(bottom: 12.h),
                                            child: _buildTherapistCard(_filteredTherapists[index]),
                                          );
                                        },
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        // Appointments Tab
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonPink,
                              child: Text(
                                'Appointments Tab',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Feedback Tab
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonPink,
                              child: Text(
                                'Feedback Tab',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        ),
    );
  }

  Widget _buildTherapistCard(Map<String, dynamic> therapist) {
    final name = therapist['name'] ?? 'Unknown';
    final specialization = therapist['specialization'] ?? '';
    final rating = therapist['rating'] ?? 'N/A';
    final subtitle = specialization.isNotEmpty ? specialization : 'Rating: $rating';

    return PremiumListCard(
      title: name,
      subtitle: subtitle,
      leadingIcon: Icons.spa_rounded,
      accentColor: NeonTheme.neonPink,
      padding: EdgeInsets.all(20.w),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
