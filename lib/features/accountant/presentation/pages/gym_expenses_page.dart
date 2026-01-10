import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class GymExpensesPage extends StatefulWidget {
  const GymExpensesPage({super.key});

  @override
  State<GymExpensesPage> createState() => _GymExpensesPageState();
}

class _GymExpensesPageState extends State<GymExpensesPage> {
  final RxList<dynamic> _expenses = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxBool _showForm = false.obs;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _vendorController = TextEditingController();
  final RxString _category = 'equipment'.obs;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _fetchExpenses();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _vendorController.dispose();
    super.dispose();
  }

  Future<void> _fetchExpenses() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching gym expenses...');
      final response = await api.accountantApi.getGymExpenses();
      print('✅ Gym expenses response: ${response.runtimeType}');
      
      if (response is List) {
        _expenses.value = response;
        print('✅ Loaded ${_expenses.length} expenses');
      } else if (response is Map) {
        final data = (response as Map)['data'];
        _expenses.value = data != null && data is List ? data : <dynamic>[];
        print('✅ Loaded ${_expenses.length} expenses from data');
      } else {
        _expenses.value = <dynamic>[];
        print('⚠️ Unexpected response format');
      }
    } catch (e) {
      print('❌ Error fetching gym expenses: $e');
      Get.snackbar('Error', 'Failed to fetch expenses: ${e.toString()}');
      _expenses.value = <dynamic>[];
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _createExpense() async {
    if (_amountController.text.isEmpty || _descriptionController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields.');
      return;
    }

    try {
      final payload = {
        'amount': _amountController.text,
        'description': _descriptionController.text,
        'expense_date': _dateController.text,
        'category': _category.value,
        if (_vendorController.text.isNotEmpty) 'vendor': _vendorController.text,
      };
      print('📤 Creating gym expense: $payload');
      await api.accountantApi.createGymExpense(payload);
      Get.snackbar('Success', 'Expense recorded successfully!');
      _showForm.value = false;
      _clearForm();
      _fetchExpenses();
    } catch (e) {
      print('❌ Error creating gym expense: $e');
      Get.snackbar('Error', 'Failed to create expense: ${e.toString()}');
    }
  }

  void _clearForm() {
    _amountController.clear();
    _descriptionController.clear();
    _vendorController.clear();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _category.value = 'equipment';
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.tryParse(dateStr);
      if (parsedDate != null) {
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      }
      return dateStr;
    } catch (e) {
      return dateStr;
    }
  }

  double _getAmountValue(dynamic amount) {
    if (amount == null) return 0.0;
    if (amount is double) return amount;
    if (amount is int) return amount.toDouble();
    if (amount is String) {
      return double.tryParse(amount) ?? 0.0;
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange));
          }

          final totalExpenses = _expenses.fold<double>(0.0, (sum, item) {
            final amount = item is Map ? item['amount'] : 0.0;
            return sum + _getAmountValue(amount);
          });

          return RefreshIndicator(
            onRefresh: _fetchExpenses,
            color: NeonTheme.neonOrange,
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
                            color: NeonTheme.neonOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            color: NeonTheme.neonOrange,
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
                                'GYM EXPENSES',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Track and manage expenses',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(_showForm.value ? Icons.close_rounded : Icons.add_rounded, color: NeonTheme.neonOrange, size: 24.sp),
                          onPressed: () => _showForm.value = !_showForm.value,
                          tooltip: _showForm.value ? 'Close Form' : 'Add Expense',
                        ),
                        IconButton(
                          icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonOrange, size: 24.sp),
                          onPressed: _fetchExpenses,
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
                      title: 'Total Expenses',
                      value: '₹${totalExpenses.toStringAsFixed(2)}',
                      icon: Icons.currency_rupee_rounded,
                      accentColor: NeonTheme.error,
                    ),
                  ),
                ),

                // Form Section
                Obx(() => _showForm.value
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonOrange,
                            enableGlow: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Add New Expense',
                                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                SizedBox(height: 20.h),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              decoration: InputDecoration(
                                labelText: 'Amount',
                                labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                prefixIcon: Icon(Icons.currency_rupee_rounded, color: NeonTheme.neonOrange),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 2,
                              style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              decoration: InputDecoration(
                                labelText: 'Description',
                                labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                prefixIcon: Icon(Icons.description_rounded, color: NeonTheme.neonOrange),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            TextFormField(
                              controller: _vendorController,
                              style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              decoration: InputDecoration(
                                labelText: 'Vendor (Optional)',
                                labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                prefixIcon: Icon(Icons.store_rounded, color: NeonTheme.neonOrange),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                  builder: (context, child) {
                                    return Theme(
                                      data: ThemeData.dark().copyWith(
                                        primaryColor: NeonTheme.neonOrange,
                                        colorScheme: ColorScheme.dark(primary: NeonTheme.neonOrange),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (date != null) {
                                  _dateController.text = DateFormat('yyyy-MM-dd').format(date);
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
                                    Icon(Icons.calendar_today_rounded, color: NeonTheme.neonOrange, size: 20.sp),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Date', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                          SizedBox(height: 4.h),
                                          Text(_dateController.text, style: TextStyle(fontSize: 15.sp, color: NeonTheme.textPrimary, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_right_rounded, color: NeonTheme.textSecondary),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _category.value,
                                decoration: InputDecoration(
                                  labelText: 'Category',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  border: InputBorder.none,
                                ),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                items: const [
                                  DropdownMenuItem(value: 'equipment', child: Text('Equipment')),
                                  DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
                                  DropdownMenuItem(value: 'utilities', child: Text('Utilities')),
                                  DropdownMenuItem(value: 'supplies', child: Text('Supplies')),
                                  DropdownMenuItem(value: 'other', child: Text('Other')),
                                ],
                                onChanged: (value) => _category.value = value ?? 'equipment',
                              ),
                            ),
                                SizedBox(height: 20.h),
                                ElevatedButton(
                                  onPressed: _createExpense,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: NeonTheme.neonOrange,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.symmetric(vertical: 16.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_rounded, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text('Add Expense', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SliverToBoxAdapter(child: SizedBox.shrink())),
                // Expenses Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'EXPENSES',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Expenses List
                Obx(() => _expenses.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonOrange,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                  SizedBox(height: 20.h),
                                  Text(
                                    'No expenses found',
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
                            final expense = _expenses[index] is Map
                                ? _expenses[index] as Map<String, dynamic>
                                : <String, dynamic>{};
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildExpenseCard(expense),
                            );
                          },
                          childCount: _expenses.length,
                        ),
                      )),
              ],
            ),
          );
        }),
            ),
    );
  }

  Widget _buildExpenseCard(Map<String, dynamic> expense) {
    final amount = _getAmountValue(expense['amount']);
    final description = expense['description'] ?? 'N/A';
    final date = _formatDate(expense['expense_date'] ?? expense['date'] ?? expense['created_at']);
    final category = expense['category'] ?? 'other';
    final vendor = expense['vendor']?.toString();
    final subtitle = date + (vendor != null ? ' • $vendor' : '');

    return PremiumListCard(
      title: description,
      subtitle: subtitle,
      trailing: '₹${amount.toStringAsFixed(2)}',
      leadingIcon: Icons.remove_circle_rounded,
      accentColor: NeonTheme.error,
      padding: EdgeInsets.all(20.w),
    );
  }
}
