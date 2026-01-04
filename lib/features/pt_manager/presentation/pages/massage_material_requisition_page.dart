import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class MassageMaterialRequisitionPage extends StatefulWidget {
  const MassageMaterialRequisitionPage({super.key});

  @override
  State<MassageMaterialRequisitionPage> createState() => _MassageMaterialRequisitionPageState();
}

class _MassageMaterialRequisitionPageState extends State<MassageMaterialRequisitionPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _requisitions = [];
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();
  String _priority = 'medium';
  DateTime? _requiredDate;

  @override
  void initState() {
    super.initState();
    _fetchRequisitions();
  }

  Future<void> _fetchRequisitions() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/pt-manager/massage/material-requisitions');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _requisitions = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch requisitions');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createRequisition() async {
    if (!_formKey.currentState!.validate()) return;
    if (_requiredDate == null) {
      Get.snackbar('Error', 'Please select required date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/pt-manager/massage/material-requisitions',
        body: {
          'item_name': _itemNameController.text,
          'quantity': int.tryParse(_quantityController.text) ?? 0,
          'unit': _unitController.text,
          'purpose': _purposeController.text,
          'priority': _priority,
          'required_date': _requiredDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Requisition created');
        setState(() {
          _showForm = false;
          _itemNameController.clear();
          _quantityController.clear();
          _unitController.clear();
          _purposeController.clear();
          _notesController.clear();
          _requiredDate = null;
        });
        _fetchRequisitions();
      } else {
        Get.snackbar('Error', 'Failed to create requisition');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create requisition');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingRequisitions = _requisitions.where((r) => r['status'] == 'pending').length;
    final approvedRequisitions = _requisitions.where((r) => r['status'] == 'approved').length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Material Requisition',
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
                      Expanded(
                        child: StatCard(
                          title: 'Pending',
                          value: '$pendingRequisitions',
                          icon: Icons.pending,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Approved',
                          value: '$approvedRequisitions',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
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
                              'New Requisition',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Item Name *',
                              controller: _itemNameController,
                              hintText: 'Enter item name',
                              prefixIcon: Icons.inventory,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: GlassTextField(
                                    label: 'Quantity *',
                                    controller: _quantityController,
                                    hintText: 'Enter quantity',
                                    prefixIcon: Icons.numbers,
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Unit',
                                    controller: _unitController,
                                    hintText: 'e.g., kg, L',
                                    prefixIcon: Icons.scale,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Purpose *',
                              controller: _purposeController,
                              hintText: 'Enter purpose',
                              prefixIcon: Icons.description,
                              maxLines: 2,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _priority,
                              decoration: InputDecoration(
                                labelText: 'Priority',
                                prefixIcon: Icon(Icons.priority_high),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'low', child: Text('Low')),
                                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                DropdownMenuItem(value: 'high', child: Text('High')),
                              ],
                              onChanged: (value) => setState(() => _priority = value ?? 'medium'),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _requiredDate ?? DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _requiredDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Required Date *',
                                controller: TextEditingController(
                                  text: _requiredDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_requiredDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                // Read-only field - disable via controller
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Enter notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Submit',
                                    onPressed: _createRequisition,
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
                    'Requisitions',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_requisitions.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.inventory_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No requisitions',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._requisitions.map((req) => _buildRequisitionCard(req)),
                ],
              ),
            ),
    );
  }

  Widget _buildRequisitionCard(Map<String, dynamic> req) {
    final requiredDate = req['required_date'] != null
        ? DateTime.tryParse(req['required_date'].toString())
        : null;
    final status = req['status'] ?? 'pending';
    final priority = req['priority'] ?? 'medium';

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
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.inventory, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req['item_name'] ?? 'Unknown Item',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${req['quantity'] ?? 0} ${req['unit'] ?? ''}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  GlassBadge(
                    label: status.toUpperCase(),
                    variant: status == 'approved'
                        ? BadgeVariant.success
                        : status == 'rejected'
                            ? BadgeVariant.error
                            : BadgeVariant.warning,
                  ),
                  SizedBox(height: 4.h),
                  GlassBadge(
                    label: priority.toUpperCase(),
                    variant: priority == 'high'
                        ? BadgeVariant.error
                        : priority == 'medium'
                            ? BadgeVariant.warning
                            : BadgeVariant.info,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Purpose', req['purpose'] ?? 'N/A'),
              _buildInfoItem('Required', requiredDate != null
                  ? DateFormat('dd MMM yyyy').format(requiredDate)
                  : 'N/A'),
            ],
          ),
          if (req['notes'] != null && req['notes'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes: ${req['notes']}',
              style: AppTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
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
    _itemNameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

