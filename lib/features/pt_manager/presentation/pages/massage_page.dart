import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Massage Management',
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: AppTheme.darkGray,
          indicatorColor: AppTheme.primaryBlue,
          tabs: [
            Tab(text: 'Therapists'),
            Tab(text: 'Appointments'),
            Tab(text: 'Feedback'),
          ],
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: GlassTextField(
                        controller: TextEditingController(text: _searchQuery),
                        hintText: 'Search therapists...',
                        prefixIcon: Icons.search,
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    Expanded(
                      child: _filteredTherapists.isEmpty
                          ? Center(
                              child: GlassCard.strong(
                                padding: EdgeInsets.all(40.w),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.spa_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'No therapists found',
                                      style: AppTheme.titleMedium.copyWith(
                                        color: AppTheme.darkGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _fetchTherapists,
                              color: AppTheme.primaryBlue,
                              child: ListView.builder(
                                itemCount: _filteredTherapists.length,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                itemBuilder: (context, index) {
                                  return _buildTherapistCard(_filteredTherapists[index]);
                                },
                              ),
                            ),
                    ),
                  ],
                ),
                Center(
                  child: GlassCard.strong(
                    padding: EdgeInsets.all(40.w),
                    child: Text(
                      'Appointments Tab',
                      style: AppTheme.titleMedium.copyWith(
                        color: AppTheme.darkGray,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: GlassCard.strong(
                    padding: EdgeInsets.all(40.w),
                    child: Text(
                      'Feedback Tab',
                      style: AppTheme.titleMedium.copyWith(
                        color: AppTheme.darkGray,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildTherapistCard(Map<String, dynamic> therapist) {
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
            child: Icon(Icons.spa, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  therapist['name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  therapist['specialization'] ?? '',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Rating: ${therapist['rating'] ?? 'N/A'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
