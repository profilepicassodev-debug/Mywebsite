import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _filteredOrders = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _menuItems = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all'; // all, pending, preparing, ready, completed, cancelled

  @override
  void initState() {
    super.initState();
    _fetchOrders();
    _fetchMenuItems();
  }

  Future<void> _fetchOrders() async {
    setState(() => _loading = true);
    try {
      final response = await api.cafeApi.getOrders(params: {});
      List<Map<String, dynamic>> ordersList = [];
      if (response is List) {
        ordersList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      }
      setState(() {
        _orders = ordersList;
      });
      _applyFilters();
    } catch (e) {
      print('❌ Error fetching orders: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch orders. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _orders = [];
          _filteredOrders = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _fetchMenuItems() async {
    try {
      final response = await api.cafeApi.getMenu(params: {});
      List<Map<String, dynamic>> itemsList = [];
      if (response is List) {
        itemsList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      }
      setState(() {
        _menuItems = itemsList;
      });
    } catch (e) {
      print('❌ Error fetching menu items: $e');
    }
  }

  Future<void> _fetchMembers({String? search}) async {
    try {
      final params = <String, String>{'limit': '1000'};
      if (search != null && search.isNotEmpty) {
        params['search'] = search;
      }
      final response = await api.membersApi.getAll(params: params);
      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = List<Map<String, dynamic>>.from(response);
      } else if (response is Map) {
        final data = response['data'];
        if (data is List) {
          membersList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
        } else if (data is Map && data['data'] is List) {
          membersList = List<Map<String, dynamic>>.from((data['data'] as List).map((e) => e as Map<String, dynamic>));
        }
      }
      setState(() {
        _members = membersList;
      });
    } catch (e) {
      print('❌ Error fetching members: $e');
    }
  }

  void _applyFilters() {
    setState(() {
      List<Map<String, dynamic>> filtered = List.from(_orders);

      // Status filter
      if (_statusFilter != 'all') {
        filtered = filtered.where((order) {
          final status = (order['status'] ?? '').toString().toLowerCase();
          return status == _statusFilter.toLowerCase();
        }).toList();
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        filtered = filtered.where((order) {
          final orderId = (order['id'] ?? '').toString().toLowerCase();
          final orderNumber = (order['order_number'] ?? order['orderNumber'] ?? '').toString().toLowerCase();
          final memberName = (order['member_name'] ?? order['memberName'] ?? '').toString().toLowerCase();
          final memberMobile = (order['member_mobile'] ?? order['memberMobile'] ?? '').toString().toLowerCase();
          final total = (order['total'] ?? order['total_amount'] ?? '').toString().toLowerCase();
          
          // Check items
          final items = order['items'] ?? [];
          bool itemsMatch = false;
          if (items is List) {
            itemsMatch = items.any((item) {
              final itemName = (item['name'] ?? '').toString().toLowerCase();
              return itemName.contains(searchLower);
            });
          }
          
          return orderId.contains(searchLower) ||
              orderNumber.contains(searchLower) ||
              memberName.contains(searchLower) ||
              memberMobile.contains(searchLower) ||
              total.contains(searchLower) ||
              itemsMatch;
        }).toList();
      }

      _filteredOrders = filtered;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onStatusFilterChanged(String status) {
    setState(() {
      _statusFilter = status;
    });
    _applyFilters();
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await api.cafeApi.updateOrder(orderId, {'status': status});
      Get.snackbar(
        'Success',
        'Order status updated',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
      );
      _fetchOrders();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update order status: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    }
  }

  void _showCreateOrderDialog() {
    String? selectedMemberId;
    String? selectedMemberName;
    String? selectedMemberMobile;
    String orderType = 'dine_in';
    List<Map<String, dynamic>> orderItems = [
      {'name': '', 'quantity': 1, 'price': 0.0, 'image_url': null, 'description': null}
    ];
    TextEditingController memberSearchController = TextEditingController();
    bool isSaving = false;
    Timer? searchDebounce;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setDialogState) => Container(
          height: Get.height * 0.9,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'NEW ORDER',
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
              // Form Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Member Selection
                      Text(
                        'Member *',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: TextField(
                          controller: memberSearchController,
                          decoration: InputDecoration(
                            hintText: 'Search member by name or phone...',
                            hintStyle: TextStyle(color: Colors.black54, fontSize: 14.sp),
                            prefixIcon: Icon(Icons.person_rounded, color: Colors.black54),
                            border: InputBorder.none,
                          ),
                          style: TextStyle(color: Colors.black, fontSize: 14.sp),
                          onChanged: (value) {
                            if (searchDebounce?.isActive ?? false) {
                              searchDebounce!.cancel();
                            }
                            searchDebounce = Timer(const Duration(milliseconds: 300), () {
                              _fetchMembers(search: value);
                            });
                            if (value.isEmpty) {
                              setDialogState(() {
                                selectedMemberId = null;
                                selectedMemberName = null;
                                selectedMemberMobile = null;
                              });
                            }
                          },
                        ),
                      ),
                      if (_members.isNotEmpty) ...[
                        SizedBox(height: 8.h),
                        Container(
                          constraints: BoxConstraints(maxHeight: 200.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _members.length,
                            itemBuilder: (context, index) {
                              final member = _members[index];
                              final name = member['name'] ??
                                  '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim() ??
                                  'Unknown';
                              final phone = member['phone'] ?? member['phone_number'] ?? member['mobile'] ?? '';
                              final id = member['id']?.toString() ?? member['_id']?.toString();
                              
                              return ListTile(
                                title: Text(name, style: TextStyle(color: Colors.black, fontSize: 14.sp)),
                                subtitle: phone.isNotEmpty
                                    ? Text(phone, style: TextStyle(color: Colors.black54, fontSize: 12.sp))
                                    : null,
                                onTap: () {
                                  setDialogState(() {
                                    selectedMemberId = id;
                                    selectedMemberName = name;
                                    selectedMemberMobile = phone;
                                    memberSearchController.text = name;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                      if (selectedMemberId != null) ...[
                        SizedBox(height: 12.h),
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selected: $selectedMemberName',
                                      style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600),
                                    ),
                                    if (selectedMemberMobile!.isNotEmpty)
                                      Text(
                                        'Mobile: $selectedMemberMobile',
                                        style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 24.h),
                      // Order Type
                      Text(
                        'Order Type *',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setDialogState(() => orderType = 'dine_in'),
                              child: Container(
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: orderType == 'dine_in'
                                      ? NeonTheme.neonBlue.withOpacity(0.3)
                                      : Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: orderType == 'dine_in'
                                        ? NeonTheme.neonBlue
                                        : Colors.white.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.local_dining_rounded,
                                      color: orderType == 'dine_in' ? NeonTheme.neonBlue : Colors.white70,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Dine In',
                                      style: TextStyle(
                                        color: orderType == 'dine_in' ? NeonTheme.neonBlue : Colors.white70,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setDialogState(() => orderType = 'take_away'),
                              child: Container(
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: orderType == 'take_away'
                                      ? NeonTheme.neonGreen.withOpacity(0.3)
                                      : Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: orderType == 'take_away'
                                        ? NeonTheme.neonGreen
                                        : Colors.white.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.takeout_dining_rounded,
                                      color: orderType == 'take_away' ? NeonTheme.neonGreen : Colors.white70,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Take Away',
                                      style: TextStyle(
                                        color: orderType == 'take_away' ? NeonTheme.neonGreen : Colors.white70,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      // Order Items
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order Items *',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setDialogState(() {
                                orderItems.add({'name': '', 'quantity': 1, 'price': 0.0, 'image_url': null, 'description': null});
                              });
                            },
                            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen, size: 18.sp),
                            label: Text(
                              'Add Item',
                              style: TextStyle(color: NeonTheme.neonGreen, fontWeight: FontWeight.w600, fontSize: 13.sp),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      ...orderItems.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final nameController = TextEditingController(text: item['name'] ?? '');
                        final quantityController = TextEditingController(text: (item['quantity'] ?? 1).toString());
                        final priceController = TextEditingController(text: (item['price'] ?? 0.0).toString());
                        
                        return Container(
                          margin: EdgeInsets.only(bottom: 16.h),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Item ${index + 1}',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (orderItems.length > 1)
                                    IconButton(
                                      icon: Icon(Icons.delete_outline_rounded, color: NeonTheme.error, size: 20.sp),
                                      onPressed: () {
                                        setDialogState(() {
                                          orderItems.removeAt(index);
                                        });
                                      },
                                    ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              // Menu Item Selection
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: 'Select Menu Item',
                                  labelStyle: TextStyle(color: Colors.white70, fontSize: 13.sp),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                ),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                items: _menuItems.map((menuItem) {
                                  final menuItemName = menuItem['name'] ?? 'Unknown';
                                  return DropdownMenuItem<String>(
                                    value: menuItemName,
                                    child: Text(
                                      menuItemName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  final menuItem = _menuItems.firstWhere((m) => m['name'] == value);
                                  setDialogState(() {
                                    orderItems[index] = {
                                      'name': menuItem['name'] ?? '',
                                      'quantity': int.tryParse(quantityController.text) ?? 1,
                                      'price': menuItem['price'] is int
                                          ? (menuItem['price'] as int).toDouble()
                                          : (menuItem['price'] is double ? menuItem['price'] : 0.0),
                                      'image_url': menuItem['images'] is List && (menuItem['images'] as List).isNotEmpty
                                          ? (menuItem['images'] as List)[0]
                                          : menuItem['image_url'],
                                      'description': menuItem['description'],
                                    };
                                    nameController.text = menuItem['name'] ?? '';
                                    priceController.text = (menuItem['price'] is int
                                            ? (menuItem['price'] as int).toDouble()
                                            : (menuItem['price'] is double ? menuItem['price'] : 0.0))
                                        .toString();
                                  });
                                },
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: quantityController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Quantity',
                                        labelStyle: TextStyle(color: Colors.white70, fontSize: 13.sp),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                      onChanged: (value) {
                                        setDialogState(() {
                                          orderItems[index]['quantity'] = int.tryParse(value) ?? 1;
                                        });
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: TextFormField(
                                      controller: priceController,
                                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                                      decoration: InputDecoration(
                                        labelText: 'Price (₹)',
                                        labelStyle: TextStyle(color: Colors.white70, fontSize: 13.sp),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                      onChanged: (value) {
                                        setDialogState(() {
                                          orderItems[index]['price'] = double.tryParse(value) ?? 0.0;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Subtotal: ₹${((orderItems[index]['quantity'] ?? 1) * (orderItems[index]['price'] ?? 0.0)).toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: NeonTheme.neonGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 24.h),
                      // Total
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              '₹${orderItems.fold<double>(0.0, (sum, item) => sum + ((item['quantity'] ?? 1) * (item['price'] ?? 0.0))).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: NeonTheme.neonGreen,
                                fontWeight: FontWeight.w900,
                                fontSize: 20.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: isSaving ? null : () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(color: Colors.white.withOpacity(0.3)),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (selectedMemberId == null) {
                                Get.snackbar('Error', 'Please select a member', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                return;
                              }
                              
                              final validItems = orderItems.where((item) {
                                return (item['name'] ?? '').toString().isNotEmpty &&
                                    (item['quantity'] ?? 0) > 0 &&
                                    (item['price'] ?? 0.0) > 0;
                              }).toList();
                              
                              if (validItems.isEmpty) {
                                Get.snackbar('Error', 'Please add at least one valid item', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                return;
                              }
                              
                              setDialogState(() => isSaving = true);
                              
                              try {
                                final totalAmount = validItems.fold<double>(
                                  0.0,
                                  (sum, item) => sum + ((item['quantity'] ?? 1) * (item['price'] ?? 0.0)),
                                );
                                
                                final formattedItems = validItems.map((item) {
                                  return <String, dynamic>{
                                    'name': item['name'],
                                    'quantity': item['quantity'],
                                    'price': item['price'],
                                    'image_url': item['image_url'],
                                    'description': item['description'],
                                  };
                                }).toList();
                                
                                await api.cafeApi.createOrder({
                                  'member_id': selectedMemberId,
                                  'member_name': selectedMemberName,
                                  'member_mobile': selectedMemberMobile,
                                  'order_type': orderType,
                                  'items': formattedItems,
                                  'total_amount': totalAmount,
                                  'status': 'pending',
                                });
                                
                                Get.back();
                                Get.snackbar(
                                  'Success',
                                  'Order created successfully',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: NeonTheme.neonGreen,
                                  colorText: Colors.white,
                                );
                                _fetchOrders();
                              } catch (e) {
                                Get.snackbar(
                                  'Error',
                                  'Failed to create order: ${e.toString()}',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: NeonTheme.error,
                                  colorText: Colors.white,
                                );
                              } finally {
                                setDialogState(() => isSaving = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: isSaving
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                              ),
                            )
                          : Text(
                              'Place Order',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.sp),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    ).then((_) {
      searchDebounce?.cancel();
      _fetchMembers(); // Reset members list
    });
  }

  String _formatTimeAgo(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Just now';
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inMinutes < 1) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
      if (difference.inHours < 24) return '${difference.inHours}h ago';
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return NeonTheme.neonYellow;
      case 'preparing':
        return NeonTheme.neonBlue;
      case 'ready':
        return NeonTheme.neonGreen;
      case 'completed':
        return NeonTheme.textSecondary;
      case 'cancelled':
        return NeonTheme.error;
      default:
        return NeonTheme.textTertiary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_rounded;
      case 'preparing':
        return Icons.local_cafe_rounded;
      case 'ready':
        return Icons.check_rounded;
      case 'completed':
        return Icons.check_circle_rounded;
      case 'cancelled':
        return Icons.close_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  int _getStatusCount(String status) {
    if (status == 'all') return _orders.length;
    return _orders.where((order) => (order['status'] ?? '').toString().toLowerCase() == status.toLowerCase()).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _fetchMembers();
          _showCreateOrderDialog();
        },
        backgroundColor: NeonTheme.neonPurple,
        icon: Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'New Order',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonPurple),
              )
            : RefreshIndicator(
                onRefresh: _fetchOrders,
                color: NeonTheme.neonPurple,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                color: NeonTheme.neonPurple,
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
                                    'ORDERS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage cafe orders',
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
                    // Status Filter Tabs
                    SliverToBoxAdapter(
                      child: Container(
                        height: 70.h,
                        margin: EdgeInsets.symmetric(horizontal: 20.w),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildStatusTab('all', 'All', Icons.receipt_long_rounded),
                            SizedBox(width: 8.w),
                            _buildStatusTab('pending', 'Pending', Icons.pending_rounded),
                            SizedBox(width: 8.w),
                            _buildStatusTab('preparing', 'Preparing', Icons.local_cafe_rounded),
                            SizedBox(width: 8.w),
                            _buildStatusTab('ready', 'Ready', Icons.check_rounded),
                            SizedBox(width: 8.w),
                            _buildStatusTab('completed', 'Completed', Icons.check_circle_rounded),
                            SizedBox(width: 8.w),
                            _buildStatusTab('cancelled', 'Cancelled', Icons.close_rounded),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 20.h)),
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
                            controller: TextEditingController(text: _searchQuery),
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search orders...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonPurple, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                            onChanged: _onSearchChanged,
                          ),
                        ),
                      ),
                    ),
                    // Orders List
                    _filteredOrders.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.receipt_long_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No orders found',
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
                                  child: _buildOrderCard(_filteredOrders[index]),
                                );
                              },
                              childCount: _filteredOrders.length,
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

  Widget _buildStatusTab(String status, String label, IconData icon) {
    final isSelected = _statusFilter == status;
    final count = _getStatusCount(status);
    return GestureDetector(
      onTap: () => _onStatusFilterChanged(status),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonPurple.withOpacity(0.3) : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonPurple : Colors.white.withOpacity(0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? NeonTheme.neonPurple : NeonTheme.textSecondary,
              size: 18.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? NeonTheme.neonPurple : NeonTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? NeonTheme.neonPurple.withOpacity(0.3)
                    : NeonTheme.textTertiary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? NeonTheme.neonPurple : NeonTheme.textTertiary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = (order['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);
    final memberName = order['member_name'] ?? order['memberName'] ?? 'N/A';
    final memberMobile = order['member_mobile'] ?? order['memberMobile'] ?? '';
    final orderType = (order['order_type'] ?? order['orderType'] ?? 'dine_in').toString().toLowerCase();
    final total = order['total'] ?? order['total_amount'] ?? 0.0;
    final totalValue = total is int ? total.toDouble() : (total is double ? total : 0.0);
    final orderId = order['id']?.toString() ?? order['_id']?.toString() ?? 'N/A';
    final orderNumber = order['order_number'] ?? order['orderNumber'] ?? 'ORD-$orderId';
    final items = order['items'] ?? [];
    final orderTime = order['created_at'] ?? order['order_time'] ?? order['orderTime'] ?? '';

    return PremiumCard(
      borderRadius: 20.0,
      accentColor: statusColor,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              border: Border(bottom: BorderSide(color: statusColor.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        orderNumber,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(Icons.person_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              memberName,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: NeonTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (memberMobile.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(Icons.phone_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                memberMobile,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '₹${totalValue.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Order Type Badge
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: orderType == 'take_away'
                        ? NeonTheme.neonGreen.withOpacity(0.2)
                        : NeonTheme.neonBlue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: orderType == 'take_away'
                          ? NeonTheme.neonGreen.withOpacity(0.4)
                          : NeonTheme.neonBlue.withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        orderType == 'take_away' ? Icons.takeout_dining_rounded : Icons.local_dining_rounded,
                        size: 14.sp,
                        color: orderType == 'take_away' ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                      ),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          orderType == 'take_away' ? 'Take Away' : 'Dine In',
                          style: TextStyle(
                            color: orderType == 'take_away' ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Spacer(),
                if (orderTime.isNotEmpty)
                  Flexible(
                    child: Text(
                      _formatTimeAgo(orderTime),
                      style: TextStyle(
                        color: NeonTheme.textTertiary,
                        fontSize: 11.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
              ],
            ),
          ),
          // Items List
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (items is List && items.isNotEmpty) ...[
                  ...(items as List).map((item) {
                    final itemName = item['name'] ?? 'Unknown';
                    final quantity = item['quantity'] ?? 1;
                    final price = item['price'] ?? 0.0;
                    final priceValue = price is int ? price.toDouble() : (price is double ? price : 0.0);
                    final imageUrl = item['image_url'];
                    final description = item['description'];
                    
                    return Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imageUrl != null && imageUrl.toString().isNotEmpty) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.network(
                                imageUrl.toString(),
                                width: 60.w,
                                height: 60.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 60.w,
                                  height: 60.w,
                                  decoration: BoxDecoration(
                                    color: NeonTheme.bgCardLight,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Icon(Icons.restaurant_rounded, color: NeonTheme.textTertiary, size: 24.sp),
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '$quantity x ',
                                      style: TextStyle(
                                        color: NeonTheme.neonPurple,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        itemName,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.sp,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                if (description != null && description.toString().isNotEmpty) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    description.toString(),
                                    style: TextStyle(
                                      color: NeonTheme.textSecondary,
                                      fontSize: 11.sp,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '₹${(quantity * priceValue).toStringAsFixed(2)}',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
          ),
          // Status Update Buttons
          if (status != 'completed' && status != 'cancelled') ...[
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              child: Row(
                children: [
                  if (status == 'pending') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(orderId, 'preparing'),
                        icon: Icon(Icons.local_cafe_rounded, size: 18.sp),
                        label: Text('Start Preparing', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonBlue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(orderId, 'cancelled'),
                        icon: Icon(Icons.close_rounded, size: 18.sp),
                        label: Text('Cancel', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.error,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                    ),
                  ] else if (status == 'preparing') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(orderId, 'ready'),
                        icon: Icon(Icons.check_rounded, size: 18.sp),
                        label: Text('Mark as Ready', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                    ),
                  ] else if (status == 'ready') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateOrderStatus(orderId, 'completed'),
                        icon: Icon(Icons.check_circle_rounded, size: 18.sp),
                        label: Text('Complete Order', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
