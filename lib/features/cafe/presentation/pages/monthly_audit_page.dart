import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MonthlyAuditPage extends StatefulWidget {
  const MonthlyAuditPage({super.key});

  @override
  State<MonthlyAuditPage> createState() => _MonthlyAuditPageState();
}

class _MonthlyAuditPageState extends State<MonthlyAuditPage> {
  List<Map<String, dynamic>> _audits = [];
  List<Map<String, dynamic>> _filteredAudits = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchAudits();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAudits() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/monthly-audit');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> auditsList = [];
      if (data is Map<String, dynamic>) {
        final auditsData = data['data'];
        if (auditsData is List) {
          auditsList = (auditsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        auditsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _audits = auditsList;
        _filteredAudits = auditsList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch audits');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredAudits = _audits;
      } else {
        _filteredAudits = _audits.where((audit) {
          final month = (audit['month'] ?? '').toString().toLowerCase();
          final date = (audit['date'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return month.contains(searchLower) || date.contains(searchLower);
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
        title: Text(
          'Monthly Audit',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () {
              Get.snackbar('Info', 'Create audit functionality coming soon', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
            },
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search audits...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredAudits.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(NeonTheme.spacing4XL),
                            decoration: NeonTheme.modernCard(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.assessment_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No audits found',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchAudits,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
                          child: ListView.builder(
                            itemCount: _filteredAudits.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildAuditCard(_filteredAudits[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildAuditCard(Map<String, dynamic> audit) {
    final month = audit['month'] ?? 'N/A';
    final date = audit['date'] ?? 'N/A';
    
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: 'Month: $month',
        subtitle: 'Date: $date',
        leadingIcon: Icons.assessment_rounded,
        accentColor: NeonTheme.neonOrange,
        onTap: () {
          Get.snackbar('Info', 'Audit details coming soon');
        },
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
