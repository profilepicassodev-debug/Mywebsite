import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class GymExpensesPage extends StatefulWidget {
  const GymExpensesPage({super.key});

  @override
  State<GymExpensesPage> createState() => _GymExpensesPageState();
}

class _GymExpensesPageState extends State<GymExpensesPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _expenses = [];
  String _filter = 'this_month';
  final _formKey = GlobalKey<FormState>();
  final _categoryController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _vendorController = TextEditingController();
  final _receiptNumberController = TextEditingController();
  final _notesController = TextEditingController();
  String _category = 'maintenance';
  String _paymentMethod = 'cash';
  DateTime? _expenseDate;

  @override
  void initState() {
    super.initState();
    _fetchExpenses();
  }

  Future<void> _fetchExpenses() async {
    setState(() => _loading = true);
    try {
      Map<String, String>? params;
      if (_filter == 'this_month') {
        final now = DateTime.now();
        params = {
          'dateFrom': DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month, 1)),
          'dateTo': DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month + 1, 0)),
        };
      } else if (_filter == 'last_month') {
        final lastMonth = DateTime.now().subtract(Duration(days: 30));
        params = {
          'dateFrom': DateFormat('yyyy-MM-dd').format(DateTime(lastMonth.year, lastMonth.month, 1)),
          'dateTo': DateFormat('yyyy-MM-dd').format(DateTime(lastMonth.year, lastMonth.month + 1, 0)),
        };
      }

      final response = await _apiService.get('/accountant/gym-expenses', queryParams: params);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _expenses = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch expenses');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createExpense() async {
    if (!_formKey.currentState!.validate()) return;
    if (_expenseDate == null) {
      Get.snackbar('Error', 'Please select expense date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/accountant/gym-expenses',
        body: {
          'category': _category,
          'amount': _amountController.text,
          'description': _descriptionController.text,
          'expense_date': _expenseDate!.toIso8601String().split('T')[0],
          'vendor': _vendorController.text,
          'payment_method': _paymentMethod,
          'receipt_number': _receiptNumberController.text,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Expense recorded');
        setState(() {
          _showForm = false;
          _amountController.clear();
          _descriptionController.clear();
          _vendorController.clear();
          _receiptNumberController.clear();
          _notesController.clear();
          _expenseDate = null;
        });
        _fetchExpenses();
      } else {
        Get.snackbar('Error', 'Failed to record expense');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to record expense');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalExpenses = _expenses.fold<double>(0, (sum, e) => sum + (double.tryParse(e['amount']?.toString() ?? '0') ?? 0));

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Gym Expenses',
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
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildFilterTab('all', 'All'),
                      SizedBox(width: 8.w),
                      _buildFilterTab('this_month', 'This Month'),
                      SizedBox(width: 8.w),
                      _buildFilterTab('last_month', 'Last Month'),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  StatCard(
                    title: 'Total Expenses',
                    value: '₹${totalExpenses.toStringAsFixed(0)}',
                    icon: Icons.currency_rupee,
                    color: AppTheme.error,
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Record Expense',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _category,
                              decoration: InputDecoration(
                                labelText: 'Category *',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
                                DropdownMenuItem(value: 'utilities', child: Text('Utilities')),
                                DropdownMenuItem(value: 'supplies', child: Text('Supplies')),
                                DropdownMenuItem(value: 'equipment', child: Text('Equipment')),
                                DropdownMenuItem(value: 'staff', child: Text('Staff')),
                                DropdownMenuItem(value: 'other', child: Text('Other')),
                              ],
                              onChanged: (value) => setState(() => _category = value ?? 'maintenance'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Amount (₹) *',
                              controller: _amountController,
                              hintText: 'Enter amount',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Description *',
                              controller: _descriptionController,
                              hintText: 'Enter description',
                              prefixIcon: Icons.description,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _expenseDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Expense Date *',
                                controller: TextEditingController(
                                  text: _expenseDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_expenseDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Vendor',
                              controller: _vendorController,
                              hintText: 'Enter vendor name',
                              prefixIcon: Icons.store,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _paymentMethod,
                              decoration: InputDecoration(
                                labelText: 'Payment Method',
                                prefixIcon: Icon(Icons.payment),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'cash', child: Text('Cash')),
                                DropdownMenuItem(value: 'card', child: Text('Card')),
                                DropdownMenuItem(value: 'upi', child: Text('UPI')),
                                DropdownMenuItem(value: 'online', child: Text('Online')),
                                DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
                              ],
                              onChanged: (value) => setState(() => _paymentMethod = value ?? 'cash'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Receipt Number',
                              controller: _receiptNumberController,
                              hintText: 'Enter receipt number',
                              prefixIcon: Icons.receipt,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Record',
                                    onPressed: _createExpense,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Expenses',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_expenses.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No expenses',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._expenses.map((expense) => _buildExpenseCard(expense)),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filter = filter;
            _fetchExpenses();
          });
        },
        child: GlassCard(
          padding: EdgeInsets.all(16.w),
          child: Text(
            label,
            style: AppTheme.labelLarge.copyWith(
              color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseCard(Map<String, dynamic> expense) {
    final expenseDate = expense['expense_date'] != null
        ? DateTime.tryParse(expense['expense_date'].toString())
        : null;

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
                      AppTheme.error.withValues(alpha: 0.3),
                      AppTheme.error.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.receipt_long, color: AppTheme.error, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense['description'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      expense['category'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${expense['amount'] ?? '0'}',
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                  color: AppTheme.error,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Date', expenseDate != null
                  ? DateFormat('dd MMM yyyy').format(expenseDate)
                  : 'N/A'),
              _buildInfoItem('Payment', expense['payment_method'] ?? 'N/A'),
            ],
          ),
          if (expense['vendor'] != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Vendor: ${expense['vendor']}',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.darkGray,
                fontSize: 12.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _vendorController.dispose();
    _receiptNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

