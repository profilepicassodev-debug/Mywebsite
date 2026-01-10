import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';
import 'package:intl/intl.dart';

class FrontDeskPaymentsPage extends StatefulWidget {
  const FrontDeskPaymentsPage({super.key});

  @override
  State<FrontDeskPaymentsPage> createState() => _FrontDeskPaymentsPageState();
}

class _FrontDeskPaymentsPageState extends State<FrontDeskPaymentsPage> with RealtimeRefreshMixin {
  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> _filteredPayments = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Start real-time auto-refresh (fetches immediately, then every 10 seconds)
    startAutoRefresh();
  }
  
  // Override fetchData from RealtimeRefreshMixin
  @override
  Future<void> fetchData() async {
    return _fetchPayments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPayments() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching payments...');
      final response = await api.paymentsApi.getAll();
      print('✅ Payments response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> paymentsList = [];
      if (response is List) {
        paymentsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final mapResponse = response as Map;
        final dynamicData = mapResponse['data'];
        if (dynamicData != null && dynamicData is List) {
          final listData = dynamicData as List;
          paymentsList = listData.map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Parsed ${paymentsList.length} payments');
      setState(() {
        _payments = paymentsList;
        _filteredPayments = paymentsList;
      });
    } catch (e) {
      print('❌ Error fetching payments: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch payments. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() {
        _payments = [];
        _filteredPayments = [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredPayments = _payments;
      } else {
        _filteredPayments = _payments.where((payment) {
          final memberName = (payment['member_name'] ?? payment['member']?['name'] ?? '').toString().toLowerCase();
          final amount = (payment['amount'] ?? '').toString().toLowerCase();
          final date = (payment['date'] ?? payment['created_at'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || amount.contains(searchLower) || date.contains(searchLower);
        }).toList();
      }
    });
  }

  double _getNumericValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
        return NeonTheme.neonGreen;
      case 'pending':
        return NeonTheme.neonOrange;
      case 'failed':
      case 'cancelled':
        return NeonTheme.warning;
      default:
        return NeonTheme.textSecondary;
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(date.toString());
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPaymentDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Payment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchPayments,
                color: NeonTheme.neonGreen,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.payment_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'PAYMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage payment transactions',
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
                              hintText: 'Search payments...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Payments List
                    _filteredPayments.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.payment_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No payments found',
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
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildPaymentCard(_filteredPayments[index]),
                                );
                              },
                              childCount: _filteredPayments.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final memberName = payment['member_name'] ?? payment['member']?['name'] ?? 'Unknown';
    final amount = _getNumericValue(payment['amount']);
    final status = (payment['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final date = _formatDate(payment['date'] ?? payment['created_at']);
    final formattedAmount = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(amount);

    return PremiumListCard(
      title: memberName,
      subtitle: date,
      trailing: formattedAmount,
      leadingIcon: Icons.payment_rounded,
      accentColor: statusColor,
      onTap: () => _showPaymentDialog(payment: payment),
      padding: EdgeInsets.all(20.w),
      customTrailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formattedAmount,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: statusColor,
            ),
          ),
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog({Map<String, dynamic>? payment}) {
    final memberIdController = TextEditingController(text: payment?['member_id'] ?? '');
    final memberNameController = TextEditingController(text: payment?['member_name'] ?? payment?['member']?['name'] ?? '');
    final amountController = TextEditingController(text: payment?['amount']?.toString() ?? '');
    final descriptionController = TextEditingController(text: payment?['description'] ?? '');
    final transactionIdController = TextEditingController(text: payment?['transaction_id'] ?? '');
    final paymentDateController = TextEditingController(text: payment?['payment_date'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now()));
    String selectedPaymentMethod = payment?['payment_method'] ?? 'cash';
    String selectedStatus = payment?['status'] ?? 'completed';
    bool isSaving = false;
    List<Map<String, dynamic>> members = [];

    Future<void> fetchMembers() async {
      try {
        final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
        List<Map<String, dynamic>> membersList = [];
        if (response is List) {
          membersList = List<Map<String, dynamic>>.from(response);
        } else if (response is Map) {
          final data = response['data'];
          if (data is List) {
            membersList = List<Map<String, dynamic>>.from(data);
          }
        }
        members = membersList;
      } catch (e) {
        print('❌ Error fetching members: $e');
      }
    }

    // Fetch members first
    fetchMembers().then((_) {
      Get.bottomSheet(
        StatefulBuilder(
          builder: (context, setState) => Container(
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
                    children: [
                      Expanded(
                        child: Text(
                          payment == null ? 'CREATE PAYMENT' : 'EDIT PAYMENT',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 20.sp,
                            color: Colors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  
                  // Member Selection
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Member *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.person_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      dropdownColor: Colors.white,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      value: memberIdController.text.isNotEmpty ? memberIdController.text : null,
                      items: members.map((member) {
                        final id = member['id']?.toString() ?? '';
                        final name = member['name'] ?? member['first_name'] ?? 'Unknown';
                        return DropdownMenuItem(
                          value: id,
                          child: Text(name),
                          onTap: () {
                            memberIdController.text = id;
                            memberNameController.text = name;
                          },
                        );
                      }).toList(),
                      onChanged: (value) {
                        final member = members.firstWhere((m) => m['id']?.toString() == value);
                        setState(() {
                          memberIdController.text = value ?? '';
                          memberNameController.text = member['name'] ?? member['first_name'] ?? '';
                        });
                      },
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  
                  // Amount
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Amount *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.currency_rupee_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  
                  // Payment Method
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: selectedPaymentMethod,
                      decoration: InputDecoration(
                        labelText: 'Payment Method *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.payment_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      dropdownColor: Colors.white,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      items: ['cash', 'card', 'upi', 'bank_transfer', 'other'].map((method) {
                        return DropdownMenuItem(
                          value: method,
                          child: Text(method[0].toUpperCase() + method.substring(1).replaceAll('_', ' ')),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedPaymentMethod = value ?? 'cash'),
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  
                  // Payment Date
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: paymentDateController,
                      readOnly: true,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Payment Date *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.event_rounded, color: Colors.black54),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              paymentDateController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  
                  // Description
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Description',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.description_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  
                  // Status
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.info_rounded, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      dropdownColor: Colors.white,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      items: ['completed', 'pending', 'failed', 'refunded'].map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status[0].toUpperCase() + status.substring(1)),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedStatus = value ?? 'completed'),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isSaving ? null : () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NeonTheme.bgCardLight,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                          ),
                          child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isSaving ? null : () async {
                            if (memberIdController.text.trim().isEmpty || amountController.text.trim().isEmpty) {
                              Get.snackbar('Error', 'Member and amount are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                              return;
                            }
                            
                            setState(() => isSaving = true);
                            try {
                              final data = {
                                'member_id': memberIdController.text.trim(),
                                'amount': double.tryParse(amountController.text.trim()) ?? 0.0,
                                'payment_method': selectedPaymentMethod,
                                'payment_date': '${paymentDateController.text.trim()}T00:00:00Z',
                                'status': selectedStatus,
                              };
                              if (descriptionController.text.trim().isNotEmpty) {
                                data['description'] = descriptionController.text.trim();
                              }
                              if (transactionIdController.text.trim().isNotEmpty) {
                                data['transaction_id'] = transactionIdController.text.trim();
                              }
                              
                              await api.paymentsApi.create(data);
                              Get.snackbar('Success', 'Payment created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                              Get.back();
                              _fetchPayments();
                            } catch (e) {
                              Get.snackbar('Error', 'Failed to create payment: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            } finally {
                              if (mounted) setState(() => isSaving = false);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NeonTheme.neonGreen,
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                          ),
                          child: isSaving
                              ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                              : Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
    });
  }
}
