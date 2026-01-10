import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class CashHandoverPage extends StatefulWidget {
  const CashHandoverPage({super.key});

  @override
  State<CashHandoverPage> createState() => _CashHandoverPageState();
}

class _CashHandoverPageState extends State<CashHandoverPage> {
  List<Map<String, dynamic>> _handovers = [];
  bool _loading = true;
  bool _showForm = false;

  final _amountController = TextEditingController();
  final _handedToController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchHandovers();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _handedToController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchHandovers() async {
    setState(() => _loading = true);
    try {
      final response = await api.accountantApi.getCashHandover(params: {});
      List<Map<String, dynamic>> handoversList = [];
      if (response is List) {
        handoversList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            handoversList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          handoversList = [];
        }
      }
      
      setState(() {
        _handovers = handoversList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching cash handovers: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load cash handovers. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _handovers = [];
          _loading = false;
        });
      }
    }
  }

  Future<void> _saveHandover() async {
    if (_amountController.text.isEmpty || _handedToController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields');
      return;
    }

    try {
      await api.accountantApi.createCashHandover({
        'amount': double.parse(_amountController.text),
        'handed_over_to': _handedToController.text,
        'notes': _notesController.text,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
      });
      Get.snackbar('Success', 'Cash handover recorded successfully');
      setState(() {
        _showForm = false;
        _amountController.clear();
        _handedToController.clear();
        _notesController.clear();
        _selectedDate = DateTime.now();
      });
      _fetchHandovers();
    } catch (e) {
      print('❌ Error saving cash handover: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to save. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  double get _totalAmount => _handovers.fold(0.0, (sum, h) => sum + ((h['amount'] ?? 0) as num).toDouble());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchHandovers,
                color: NeonTheme.neonGreen,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.handshake_rounded,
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
                                    'CASH HANDOVER',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Record cash handovers',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: NeonTheme.neonGreen),
                              onPressed: () => setState(() => _showForm = !_showForm),
                              tooltip: _showForm ? 'Close form' : 'Add handover',
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
                              onPressed: _fetchHandovers,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Total Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Total Handed Over',
                          value: '₹${_totalAmount.toStringAsFixed(0)}',
                          icon: Icons.currency_rupee_rounded,
                          accentColor: NeonTheme.neonGreen,
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            enableGlow: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Record Cash Handover',
                                  style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                TextFormField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  decoration: InputDecoration(
                                    labelText: 'Amount (₹)',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.currency_rupee_rounded, color: NeonTheme.neonGreen),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.95),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                TextFormField(
                                  controller: _handedToController,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  decoration: InputDecoration(
                                    labelText: 'Handed Over To',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.person_rounded, color: NeonTheme.neonGreen),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.95),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedDate,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now(),
                                      builder: (context, child) {
                                        return Theme(
                                          data: ThemeData.dark().copyWith(
                                            primaryColor: NeonTheme.neonGreen,
                                            colorScheme: ColorScheme.dark(primary: NeonTheme.neonGreen),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (picked != null) {
                                      setState(() => _selectedDate = picked);
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(16.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Date', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                              SizedBox(height: 4.h),
                                              Text(DateFormat('MMM dd, yyyy').format(_selectedDate), style: TextStyle(fontSize: 15.sp, color: NeonTheme.textPrimary, fontWeight: FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.chevron_right_rounded, color: NeonTheme.textSecondary),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                TextFormField(
                                  controller: _notesController,
                                  maxLines: 2,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  decoration: InputDecoration(
                                    labelText: 'Notes (Optional)',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.note_rounded, color: NeonTheme.neonGreen),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.95),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 20.h),
                                ElevatedButton(
                                  onPressed: _saveHandover,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: NeonTheme.neonGreen,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.symmetric(vertical: 16.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.save_rounded, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('Record Handover', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    // History Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'HISTORY',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Handovers List
                    _handovers.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.handshake_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No handovers found',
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
                                  child: _buildHandoverCard(_handovers[index]),
                                );
                              },
                              childCount: _handovers.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHandoverCard(Map<String, dynamic> handover) {
    final date = DateTime.tryParse(handover['date'] ?? handover['created_at'] ?? '') ?? DateTime.now();
    final amount = ((handover['amount'] ?? 0) as num).toDouble();
    final subtitle = DateFormat('MMM dd, yyyy').format(date);
    final notes = handover['notes']?.toString();

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonGreen,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      handover['handed_over_to'] ?? 'Unknown',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: NeonTheme.neonGreen,
                ),
              ),
            ],
          ),
          if (notes != null && notes.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Divider(color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Text(
              notes,
              style: TextStyle(
                fontSize: 13.sp,
                color: NeonTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}