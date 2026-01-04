import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Appointment Letters', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchLetters,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: TextField(
                    onChanged: _onSearchChanged,
                    style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                    decoration: InputDecoration(
                      hintText: 'Search appointment letters...',
                      hintStyle: TextStyle(color: NeonTheme.textSecondary.withOpacity(0.6)),
                      prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredLetters.isEmpty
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
                                Icon(Icons.description_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No appointment letters found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchLetters,
                          color: NeonTheme.neonBlue,
                          child: ListView.builder(
                            itemCount: _filteredLetters.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildLetterCard(_filteredLetters[index]);
                            },
                          ),
                        ),
                ),
              ],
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
    
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonBlue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.description_rounded, color: NeonTheme.neonBlue, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staffName.toString(),
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Text(
                  'Position: $position',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Date: $formattedDate',
                  style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
