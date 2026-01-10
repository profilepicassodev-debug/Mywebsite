import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class TerminationLettersPage extends StatefulWidget {
  const TerminationLettersPage({super.key});

  @override
  State<TerminationLettersPage> createState() => _TerminationLettersPageState();
}

class _TerminationLettersPageState extends State<TerminationLettersPage> {
  List<Map<String, dynamic>> _terminationLetters = [];
  List<Map<String, dynamic>> _filteredLetters = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchTerminationLetters();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTerminationLetters() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/hrm/termination-letters');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> lettersList = [];
      if (data is Map<String, dynamic>) {
        final lettersData = data['data'];
        if (lettersData is List) {
          lettersList = (lettersData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        lettersList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _terminationLetters = lettersList;
        _filteredLetters = lettersList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch termination letters');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredLetters = _terminationLetters;
      } else {
        _filteredLetters = _terminationLetters.where((letter) {
          final staffName = (letter['staff_name'] ?? '').toString().toLowerCase();
          final reason = (letter['reason'] ?? '').toString().toLowerCase();
          final date = (letter['date'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return staffName.contains(searchLower) || reason.contains(searchLower) || date.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        color: NeonTheme.neonRed.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.block_rounded,
                        color: NeonTheme.neonRed,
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
                            'TERMINATION LETTERS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage termination letters',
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
            if (_loading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: NeonTheme.neonGreen),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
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
                        hintText: 'Search termination letters...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
              ),
              _filteredLetters.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.w),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonRed,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.block_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No termination letters found',
                                  style: TextStyle(
                                    fontSize: 16.sp,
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
                            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                            child: _buildLetterCard(_filteredLetters[index]),
                          );
                        },
                        childCount: _filteredLetters.length,
                      ),
                    ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLetterCard(Map<String, dynamic> letter) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonRed),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(NeonTheme.neonRed),
            child: Icon(Icons.cancel_rounded, color: NeonTheme.neonRed, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  letter['staff_name'] ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Reason: ${letter['reason'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Date: ${letter['date'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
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
}
