import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class CashHandoverPage extends StatefulWidget {
  const CashHandoverPage({super.key});

  @override
  State<CashHandoverPage> createState() => _CashHandoverPageState();
}

class _CashHandoverPageState extends State<CashHandoverPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _handovers = [];
  List<Map<String, dynamic>> _filteredHandovers = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchHandovers();
  }

  Future<void> _fetchHandovers() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/accountant/cash-handover');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final handoversList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _handovers = handoversList;
          _filteredHandovers = handoversList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch handovers');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredHandovers = _handovers;
      } else {
        _filteredHandovers = _handovers.where((handover) {
          final amount = (handover['amount'] ?? '').toString().toLowerCase();
          final fromStaff = (handover['from_staff'] ?? '').toString().toLowerCase();
          final toStaff = (handover['to_staff'] ?? '').toString().toLowerCase();
          final date = (handover['date'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return amount.contains(searchLower) || fromStaff.contains(searchLower) || toStaff.contains(searchLower) || date.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Cash Handover',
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
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () {
        // TODO: Add cash handover
      },
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search handovers...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredHandovers.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.attach_money_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No handovers found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchHandovers,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredHandovers.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildHandoverCard(_filteredHandovers[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildHandoverCard(Map<String, dynamic> handover) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.success.withValues(alpha: 0.3),
                      AppTheme.success.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.attach_money, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Amount: ₹${handover['amount'] ?? '0'}',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                    color: AppTheme.success,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Text(
            'From: ${handover['from_staff'] ?? 'N/A'}',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'To: ${handover['to_staff'] ?? 'N/A'}',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Date: ${handover['date'] ?? 'N/A'}',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.darkGray,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }
}
