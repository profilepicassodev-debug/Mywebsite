import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AdminPaymentsPage extends StatefulWidget {
  const AdminPaymentsPage({super.key});

  @override
  State<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends State<AdminPaymentsPage> {
  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> _filteredPayments = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'completed', 'pending', 'failed', 'refunded'
  DateTime? _startDate;
  DateTime? _endDate;
  
  // Stats
  double _totalRevenue = 0.0;
  int _pendingCount = 0;
  int _completedCount = 0;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _endDate = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching ALL payments (unlimited)...');
      final params = <String, String>{};
      if (_startDate != null) {
        params['dateFrom'] = DateFormat('yyyy-MM-dd').format(_startDate!);
      }
      if (_endDate != null) {
        params['dateTo'] = DateFormat('yyyy-MM-dd').format(_endDate!);
      }
      if (_statusFilter != 'all') {
        params['status'] = _statusFilter;
      }
      
      final response = await api.paymentsApi.getAll(params: params);
      List<Map<String, dynamic>> paymentsList = [];
      if (response is List) {
        paymentsList = List<Map<String, dynamic>>.from((response as List).map((e) => e as Map<String, dynamic>));
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            paymentsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          paymentsList = [];
        }
      }
      
      // Calculate stats
      double totalRevenue = 0.0;
      int pendingCount = 0;
      int completedCount = 0;
      
      for (var payment in paymentsList) {
        final amount = (payment['amount'] ?? 0.0);
        final amountValue = amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
        final status = (payment['status'] ?? 'pending').toString().toLowerCase();
        
        if (status == 'completed') {
          totalRevenue += amountValue;
          completedCount++;
        } else if (status == 'pending') {
          pendingCount++;
        }
      }
      
      print('✅ Loaded ${paymentsList.length} payments');
      print('   Total Revenue: ₹$totalRevenue');
      print('   Completed: $completedCount, Pending: $pendingCount');
      
      setState(() {
        _payments = paymentsList;
        _totalRevenue = totalRevenue;
        _pendingCount = pendingCount;
        _completedCount = completedCount;
        _applyFilters();
      });
    } catch (e) {
      print('❌ Error fetching payments: $e');
      Get.snackbar('Error', 'Failed to load payments', backgroundColor: NeonTheme.error);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredPayments = _payments.where((payment) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final memberName = (payment['member_name'] ?? payment['member'] ?? '').toString().toLowerCase();
          final amount = (payment['amount'] ?? '').toString().toLowerCase();
          final date = (payment['date'] ?? payment['payment_date'] ?? '').toString().toLowerCase();
          final transactionId = (payment['transaction_id'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!memberName.contains(searchLower) && 
              !amount.contains(searchLower) && 
              !date.contains(searchLower) &&
              !transactionId.contains(searchLower)) {
            return false;
          }
        }
        
        // Status filter (already applied in API call, but keeping for client-side filtering if needed)
        if (_statusFilter != 'all') {
          final status = (payment['status'] ?? 'pending').toString().toLowerCase();
          if (status != _statusFilter) {
            return false;
          }
        }
        
        return true;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onStatusFilterChanged(String? value) {
    setState(() {
      _statusFilter = value ?? 'all';
    });
    _fetchPayments(); // Refetch with new status filter
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _fetchPayments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'PAYMENTS',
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
      ),
      body: RefreshIndicator(
        onRefresh: _fetchPayments,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: Column(
          children: [
            // Stats Section
            Container(
              padding: EdgeInsets.all(20.w),
              color: const Color(0xFF000000),
              child: Column(
                children: [
                  // Revenue and Completed
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Revenue', '₹${(_totalRevenue / 1000).toStringAsFixed(0)}K', Icons.trending_up_rounded, NeonTheme.neonGreen)),
                      SizedBox(width: NeonTheme.spacingMD),
                      Expanded(child: _buildStatCard('Completed', '$_completedCount', Icons.check_circle_rounded, NeonTheme.neonBlue)),
                    ],
                  ),
                  SizedBox(height: NeonTheme.spacingMD),
                  // Pending and Total
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Pending', '$_pendingCount', Icons.pending_rounded, NeonTheme.neonYellow)),
                      SizedBox(width: NeonTheme.spacingMD),
                      Expanded(child: _buildStatCard('Total', '${_filteredPayments.length}', Icons.receipt_rounded, NeonTheme.neonPurple)),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  // Search bar
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      onChanged: _onSearchChanged,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search payments...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                      ),
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  // Filter pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterPill('All', 'all'),
                        SizedBox(width: NeonTheme.spacingMD),
                        _buildFilterPill('Completed', 'completed'),
                        SizedBox(width: NeonTheme.spacingMD),
                        _buildFilterPill('Pending', 'pending'),
                        SizedBox(width: NeonTheme.spacingMD),
                        _buildFilterPill('Failed', 'failed'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Payments List
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                        strokeWidth: 3,
                      ),
                    )
                  : _filteredPayments.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payment_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: NeonTheme.spacingXL),
                              Text(
                                'No payments found',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingSM),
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
                          itemCount: _filteredPayments.length,
                          padding: EdgeInsets.all(NeonTheme.spacingXL),
                          itemBuilder: (context, index) {
                            return _buildPaymentCard(_filteredPayments[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }
  
  Widget _buildFilterPill(String label, String value) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () => _onStatusFilterChanged(value),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: NeonTheme.spacing2XL,
          vertical: NeonTheme.spacingMD,
        ),
        decoration: NeonTheme.pillButton(
          color: NeonTheme.neonGreen,
          isActive: isActive,
        ),
        child: Text(
          label,
          style: NeonTheme.labelMedium.copyWith(
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final status = (payment['status'] ?? 'pending').toString().toLowerCase();
    final amount = payment['amount'] ?? 0.0;
    final amountValue = amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
    final date = payment['date'] ?? payment['payment_date'] ?? payment['created_at'] ?? '';
    final memberName = payment['member_name'] ?? payment['member'] ?? payment['member_id'] ?? 'Unknown Member';
    
    Color statusColor;
    IconData statusIcon;
    switch (status) {
      case 'completed':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'pending':
        statusColor = NeonTheme.neonYellow;
        statusIcon = Icons.pending_rounded;
        break;
      case 'failed':
        statusColor = NeonTheme.neonRed;
        statusIcon = Icons.error_rounded;
        break;
      case 'refunded':
        statusColor = NeonTheme.neonPurple;
        statusIcon = Icons.refresh_rounded;
        break;
      default:
        statusColor = NeonTheme.neonBlue;
        statusIcon = Icons.info_rounded;
    }

    // Format date
    String formattedDate = date.toString();
    try {
      if (date.toString().contains('T')) {
        formattedDate = DateFormat('MMM dd, yyyy').format(DateTime.parse(date));
      } else if (date.toString().isNotEmpty) {
        formattedDate = DateFormat('MMM dd, yyyy').format(DateTime.parse(date));
      }
    } catch (e) {
      formattedDate = date.toString();
    }

    return PremiumListCard(
      title: memberName.toString(),
      subtitle: formattedDate,
      trailing: '₹${amountValue.toStringAsFixed(0)}',
      leadingIcon: statusIcon,
      accentColor: statusColor,
      onTap: () => _viewPaymentDetails(payment),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
    );
  }

  void _viewPaymentDetails(Map<String, dynamic> payment) {
    final status = (payment['status'] ?? 'pending').toString().toLowerCase();
    Color statusColor;
    switch (status) {
      case 'completed':
        statusColor = NeonTheme.neonGreen;
        break;
      case 'pending':
        statusColor = NeonTheme.neonYellow;
        break;
      case 'failed':
        statusColor = NeonTheme.neonRed;
        break;
      default:
        statusColor = NeonTheme.neonBlue;
    }

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(NeonTheme.spacing2XL),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PAYMENT DETAILS',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20.sp,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              _buildDetailRow('Member', payment['member_name'] ?? payment['member'] ?? 'N/A'),
              _buildDetailRow('Amount', '₹${payment['amount'] ?? 0}'),
              _buildDetailRow('Status', (payment['status'] ?? 'pending').toString().toUpperCase(), statusColor),
              if (payment['payment_method'] != null)
                _buildDetailRow('Payment Method', (payment['payment_method'] ?? '').toString().replaceAll('_', ' ').toUpperCase()),
              if (payment['date'] != null || payment['payment_date'] != null)
                _buildDetailRow('Date', payment['date'] ?? payment['payment_date'] ?? 'N/A'),
              if (payment['transaction_id'] != null)
                _buildDetailRow('Transaction ID', payment['transaction_id']),
              if (payment['description'] != null)
                _buildDetailRow('Description', payment['description']),
              if (payment['notes'] != null)
                _buildDetailRow('Notes', payment['notes']),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingLG),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130.w,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: NeonTheme.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: valueColor ?? Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
