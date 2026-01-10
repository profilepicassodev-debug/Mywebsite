import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class AccountantAppointmentLettersPage extends StatefulWidget {
  const AccountantAppointmentLettersPage({super.key});

  @override
  State<AccountantAppointmentLettersPage> createState() => _AccountantAppointmentLettersPageState();
}

class _AccountantAppointmentLettersPageState extends State<AccountantAppointmentLettersPage> {
  List<Map<String, dynamic>> _letters = [];
  List<Map<String, dynamic>> _filteredLetters = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchLetters();
  }

  Future<void> _fetchLetters() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching appointment letters...');
      final response = await api.accountantApi.getAppointmentLetters();
      print('✅ Appointment letters response: ${response.runtimeType}, length: ${response is List ? response.length : 'N/A'}');
      
      List<Map<String, dynamic>> lettersList = [];
      if (response is List) {
        lettersList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          lettersList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${lettersList.length} appointment letters');
      setState(() {
        _letters = lettersList;
        _filteredLetters = lettersList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching appointment letters: $e');
      Get.snackbar('Error', 'Failed to fetch appointment letters: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredLetters = _letters;
      } else {
        _filteredLetters = _letters.where((letter) {
          final staffName = (letter['staff_name'] ?? letter['name'] ?? '').toString().toLowerCase();
          final position = (letter['position'] ?? letter['role'] ?? '').toString().toLowerCase();
          final date = (letter['date'] ?? letter['created_at'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return staffName.contains(searchLower) || position.contains(searchLower) || date.contains(searchLower);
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
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchLetters,
                color: NeonTheme.neonBlue,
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.description_rounded,
                                color: NeonTheme.neonBlue,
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
                                    'APPOINTMENT LETTERS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage staff appointment letters',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonBlue),
                              onPressed: _fetchLetters,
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
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search appointment letters...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Letters List
                    _filteredLetters.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonBlue,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.description_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No appointment letters found',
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
                                  child: _buildLetterCard(_filteredLetters[index]),
                                );
                              },
                              childCount: _filteredLetters.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLetterCard(Map<String, dynamic> letter) {
    final staffName = letter['staff_name'] ?? letter['name'] ?? letter['staff_id'] ?? 'Unknown';
    final position = letter['position'] ?? letter['role'] ?? letter['designation'] ?? 'N/A';
    final date = letter['date'] ?? letter['appointment_date'] ?? letter['created_at'] ?? '';
    String formattedDate = 'N/A';
    if (date.toString().isNotEmpty) {
      try {
        final parsedDate = DateTime.tryParse(date.toString());
        if (parsedDate != null) {
          formattedDate = DateFormat('MMM dd, yyyy').format(parsedDate);
        } else {
          formattedDate = date.toString();
        }
      } catch (e) {
        formattedDate = date.toString();
      }
    }
    final subtitle = '$position • $formattedDate';

    return PremiumListCard(
      title: staffName.toString(),
      subtitle: subtitle,
      trailing: formattedDate,
      leadingIcon: Icons.description_rounded,
      accentColor: NeonTheme.neonBlue,
      padding: EdgeInsets.all(20.w),
    );
  }
}
