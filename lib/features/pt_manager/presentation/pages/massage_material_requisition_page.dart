import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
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
      // Backend: GET /pt_manager/stock_requisition
      final response = await _apiService.get('/pt_manager/stock_requisition');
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
        // Backend: POST /pt_manager/stock_requisition
        '/pt_manager/stock_requisition',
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

      if (response.statusCode == 200 || response.statusCode == 201) {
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

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        color: NeonTheme.neonPink.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.shopping_cart_rounded,
                        color: NeonTheme.neonPink,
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
                            'MATERIAL REQUISITION',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage material requisitions',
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
            // Content will go here
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  'Requisition content',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
