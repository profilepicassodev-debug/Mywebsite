import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PTTrialPage extends StatefulWidget {
  const PTTrialPage({super.key});

  @override
  State<PTTrialPage> createState() => _PTTrialPageState();
}

class _PTTrialPageState extends State<PTTrialPage> {
  List<Map<String, dynamic>> _trials = [];
  List<Map<String, dynamic>> _filteredTrials = [];
  bool _loading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchTrials();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTrials() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching PT trials...');
      final response = await api.ApiService().get('/pt_manager/pt_trials');
      final data = api.ApiService().handleResponse(response);
      print('✅ PT trials response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> trialsList = [];
      if (data is List) {
        trialsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (data is Map) {
        final listData = data['data'];
        if (listData is List) {
          trialsList = (listData as List).map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Found ${trialsList.length} trials');
      setState(() {
        _trials = trialsList;
        _filteredTrials = trialsList;
      });
    } catch (e) {
      print('❌ Error fetching trials: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch PT trials. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _trials = [];
          _filteredTrials = [];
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
        _filteredTrials = _trials;
      } else {
        _filteredTrials = _trials.where((trial) {
          final memberName = (trial['member_name'] ?? '').toString().toLowerCase();
          final trainerName = (trial['trainer_name'] ?? '').toString().toLowerCase();
          final status = (trial['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || trainerName.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return NeonTheme.neonGreen;
      case 'completed':
        return NeonTheme.neonBlue;
      case 'cancelled':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.neonYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchTrials,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.play_circle_rounded,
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
                                    'PT TRIALS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage PT trial sessions',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonOrange),
                              onPressed: _fetchTrials,
                              tooltip: 'Refresh',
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
                              hintText: 'Search PT trials...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonOrange, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Trials List
                    _filteredTrials.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonOrange,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.play_circle_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No PT trials found',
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
                                  child: _buildTrialCard(_filteredTrials[index]),
                                );
                              },
                              childCount: _filteredTrials.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTrialCard(Map<String, dynamic> trial) {
    final memberName = trial['member_name'] ?? 'N/A';
    final trainerName = trial['trainer_name'] ?? 'N/A';
    final status = (trial['status'] ?? 'active').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final subtitle = 'Trainer: $trainerName';

    IconData statusIcon = Icons.play_circle_rounded;
    switch (status) {
      case 'completed':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'cancelled':
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        statusIcon = Icons.play_circle_rounded;
    }

    return PremiumListCard(
      title: memberName,
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: statusIcon,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
    );
  }
}
