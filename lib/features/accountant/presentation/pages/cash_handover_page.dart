import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Cash Handover', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_showForm ? Icons.close : Icons.add, color: Colors.white),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
          IconButton(icon: Icon(Icons.refresh, color: Colors.white), onPressed: _fetchHandovers),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchHandovers,
        color: NeonTheme.neonGreen,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: NeonTheme.bgCard,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.2), width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(Icons.currency_rupee_rounded, color: NeonTheme.neonGreen, size: 28.sp),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Handed Over', style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                          SizedBox(height: 4.h),
                          Text('₹${_totalAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1.0)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              if (_showForm)
                Container(
                  padding: EdgeInsets.all(20.w),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Record Cash Handover', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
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
                            borderRadius: BorderRadius.circular(16.r),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                        ),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: _saveHandover,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save_rounded, color: Colors.black, size: 20.sp),
                            SizedBox(width: 8.w),
                            Text('Record Handover', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Text('History', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
              SizedBox(height: 16.h),
              _loading
                  ? Center(child: Padding(padding: EdgeInsets.all(40.h), child: CircularProgressIndicator(color: NeonTheme.neonGreen)))
                  : _handovers.isEmpty
                      ? Center(child: Padding(padding: EdgeInsets.all(40.h), child: Text('No handovers found', style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary))))
                      : Column(
                          children: _handovers.map((handover) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Container(
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            color: NeonTheme.neonGreen.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(12.r),
                                          ),
                                          child: Icon(Icons.handshake_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                handover['handed_over_to'] ?? 'Unknown',
                                                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                DateFormat('MMM dd, yyyy').format(
                                                  DateTime.tryParse(handover['date'] ?? handover['created_at'] ?? '') ?? DateTime.now(),
                                                ),
                                                style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '₹${((handover['amount'] ?? 0) as num).toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.bold,
                                            color: NeonTheme.neonGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (handover['notes'] != null && handover['notes'].toString().isNotEmpty) ...[
                                      SizedBox(height: 8.h),
                                      Text(
                                        handover['notes'],
                                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
            ],
          ),
        ),
      ),
    );
  }
}
