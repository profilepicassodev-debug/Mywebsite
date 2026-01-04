import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import 'package:intl/intl.dart';

class EsslManagementPage extends StatefulWidget {
  const EsslManagementPage({super.key});

  @override
  State<EsslManagementPage> createState() => _EsslManagementPageState();
}

class _EsslManagementPageState extends State<EsslManagementPage> {
  List<Map<String, dynamic>> _transactions = [];
  bool _loading = true;
  String _searchQuery = '';
  String _filterProcessed = 'all';
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final response = await api.esslApi.getDatabase();
      List<Map<String, dynamic>> transactionsList = [];
      
      if (response is List) {
        transactionsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            transactionsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          transactionsList = [];
        }
      }
      if (response is Map) {
        final transactions = (response as Map)['transactions'];
        if (transactions != null && transactions is List) {
          transactionsList = List<Map<String, dynamic>>.from((transactions as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      setState(() {
        _transactions = transactionsList;
        _stats = response is Map ? Map<String, dynamic>.from(response as Map) : <String, dynamic>{};
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load eSSL data: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredTransactions {
    var filtered = _transactions;
    
    if (_filterProcessed != 'all') {
      final isProcessed = _filterProcessed == 'processed';
      filtered = filtered.where((t) => (t['processed'] ?? false) == isProcessed).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) {
        final userId = (t['essl_user_id'] ?? '').toString().toLowerCase();
        final serial = (t['serial_number'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return userId.contains(query) || serial.contains(query);
      }).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'eSSL INTEGRATION',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.sync_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            onPressed: () async {
              try {
                await api.esslApi.syncDatabase();
                Get.snackbar('Success', 'Database synced');
                _fetchData();
              } catch (e) {
                Get.snackbar('Error', 'Failed to sync: ${e.toString()}');
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              color: const Color(0xFF000000),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          '${_transactions.length}',
                          Icons.storage_rounded,
                          NeonTheme.neonBlue,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Unprocessed',
                          '${_stats['unprocessed_transactions_count'] ?? _transactions.where((t) => !(t['processed'] ?? false)).length}',
                          Icons.pending_rounded,
                          NeonTheme.neonYellow,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill('All', 'all'),
                        SizedBox(width: 10.w),
                        _buildFilterPill('Processed', 'processed'),
                        SizedBox(width: 10.w),
                        _buildFilterPill('Unprocessed', 'unprocessed'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                        strokeWidth: 3,
                      ),
                    )
                  : _filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.fingerprint_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: 20.h),
                              Text(
                                'No transactions found',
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
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(20.w),
                          itemCount: _filteredTransactions.length,
                          itemBuilder: (context, index) {
                            return _buildTransactionCard(_filteredTransactions[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1.0,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: NeonTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final isActive = _filterProcessed == value;
    return GestureDetector(
      onTap: () => setState(() => _filterProcessed = value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final processed = transaction['processed'] ?? false;
    final statusColor = processed ? NeonTheme.neonGreen : NeonTheme.neonYellow;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              processed ? Icons.check_circle_rounded : Icons.pending_rounded,
              color: statusColor,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User ID: ${transaction['essl_user_id'] ?? 'Unknown'}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Device: ${transaction['serial_number'] ?? 'Unknown'}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                if (transaction['log_date_time'] != null) ...[
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 12.sp, color: NeonTheme.textTertiary),
                      SizedBox(width: 6.w),
                      Text(
                        DateFormat('MMM dd, yyyy HH:mm:ss').format(DateTime.parse(transaction['log_date_time'])),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: NeonTheme.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: statusColor.withOpacity(0.4), width: 1),
            ),
            child: Text(
              processed ? 'PROCESSED' : 'PENDING',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w800,
                color: statusColor,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

