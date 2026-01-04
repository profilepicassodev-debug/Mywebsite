import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('PT Trials', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchTrials,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextFormField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search PT trials...',
                        hintStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredTrials.isEmpty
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
                                Icon(Icons.play_circle_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text('No PT trials found', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchTrials,
                          color: NeonTheme.neonOrange,
                          child: ListView.builder(
                            itemCount: _filteredTrials.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildTrialCard(_filteredTrials[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildTrialCard(Map<String, dynamic> trial) {
    final memberName = trial['member_name'] ?? 'N/A';
    final trainerName = trial['trainer_name'] ?? 'N/A';
    final status = (trial['status'] ?? 'active').toString().toLowerCase();
    final isActive = status == 'active';
    final statusColor = _getStatusColor(status);

    // Get initials for avatar
    final initials = memberName.isNotEmpty && memberName != 'N/A'
        ? memberName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [NeonTheme.neonOrange, NeonTheme.neonOrange.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: NeonTheme.neonOrange.withOpacity(0.3), width: 2),
            ),
            child: Center(
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Member: $memberName', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp, color: Colors.white)),
                SizedBox(height: 4.h),
                Text('Trainer: $trainerName', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            ElevatedButton(
              onPressed: () {
                // TODO: Continue trial
                Get.snackbar('Info', 'Continue trial functionality coming soon');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonOrange,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
              child: Text('Continue', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
