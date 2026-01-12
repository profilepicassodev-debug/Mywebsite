import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/cafe_order_status_popup.dart';
import '../../../../core/routing/app_routes.dart';
import 'cafe_product_detail_page.dart';

class MemberCafePage extends StatefulWidget {
  const MemberCafePage({super.key});

  @override
  State<MemberCafePage> createState() => _MemberCafePageState();
}

class _MemberCafePageState extends State<MemberCafePage> with SingleTickerProviderStateMixin {
  final RxList<dynamic> _menuItems = <dynamic>[].obs;
  final RxList<dynamic> _cartItems = <dynamic>[].obs;
  final RxList<dynamic> _myOrders = <dynamic>[].obs;
  final RxString _selectedCategory = 'all'.obs;
  final RxString _searchQuery = ''.obs;
  final RxBool _isLoading = true.obs;
  final RxBool _isLoadingOrders = false.obs;
  final RxInt _currentTab = 0.obs; // 0: Menu, 1: My Orders
  late TabController _tabController;
  Timer? _orderStatusTimer;
  
  // Popup state
  final Rx<Map<String, String>?> _activePopup = Rx<Map<String, String>?>(null); // {status, orderId, orderNumber}

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      _currentTab.value = _tabController.index;
    });
    _fetchMenu();
    _fetchMyOrders();
    _startOrderStatusPolling();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _orderStatusTimer?.cancel();
    super.dispose();
  }

  void _startOrderStatusPolling() {
    // Poll for order status updates every 5 seconds
    _orderStatusTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchMyOrders(silent: true); // Always poll, not just when on orders tab
    });
  }

  Future<void> _fetchMenu() async {
    try {
      _isLoading.value = true;
      final response = await api.cafeApi.getMenu(params: {'visible_only': 'true'});
      List<dynamic> items = [];
      if (response is List) {
        items = response;
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          items = data;
        }
      }
      _menuItems.value = items;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load menu: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchMyOrders({bool silent = false}) async {
    try {
      if (!silent) _isLoadingOrders.value = true;
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      if (memberId == null) return;

      final response = await api.cafeApi.getOrders(params: {'member_id': memberId});
      List<dynamic> orders = [];
      if (response is List) {
        orders = response;
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          orders = data;
        }
      }
      
      // Sort by most recent first
      orders.sort((a, b) {
        final aTime = a['created_at'] ?? a['order_time'] ?? '';
        final bTime = b['created_at'] ?? b['order_time'] ?? '';
        return bTime.compareTo(aTime);
      });

      // Detect status changes and show popups (check even during silent polling)
      if (_myOrders.isNotEmpty) {
        for (var newOrder in orders) {
          final newOrderId = newOrder['id']?.toString() ?? newOrder['_id']?.toString();
          final newStatus = newOrder['status'] ?? 'pending';
          
          final oldOrder = _myOrders.firstWhereOrNull(
            (o) => (o['id']?.toString() ?? o['_id']?.toString()) == newOrderId
          );
          
          if (oldOrder != null) {
            final oldStatus = oldOrder['status'] ?? 'pending';
            // Show popup for status changes to 'preparing' or 'ready' (even during silent polling)
            if (oldStatus != newStatus && (newStatus == 'preparing' || newStatus == 'ready')) {
              _showOrderStatusPopup(newStatus, newOrder);
            }
          } else if (newStatus == 'preparing' || newStatus == 'ready') {
            // New order with preparing or ready status (might have been placed from another device)
            _showOrderStatusPopup(newStatus, newOrder);
          }
        }
      }

      _myOrders.value = orders;
    } catch (e) {
      if (!silent) {
        Get.snackbar('Error', 'Failed to load orders: $e');
      }
    } finally {
      if (!silent) _isLoadingOrders.value = false;
    }
  }

  void _showOrderStatusPopup(String status, Map<String, dynamic> order) {
    final orderId = order['id']?.toString() ?? order['_id']?.toString() ?? '';
    final orderNumber = order['order_number'] ?? orderId.substring(0, 8);
    
    String title = '';
    String message = '';
    String gifPath = '';
    
    if (status == 'preparing') {
      title = '🍳 Your Food is Being Prepared!';
      message = 'Order #$orderNumber is now being prepared. We\'ll notify you when it\'s ready!';
      gifPath = 'assets/images/Food cooking.gif';
    } else if (status == 'ready') {
      title = '✅ Your Food is Ready!';
      message = 'Order #$orderNumber is ready for pickup. Thank you for your patience!';
      gifPath = 'assets/images/Food Ready.gif';
    }
    
    if (gifPath.isNotEmpty) {
      // Show the popup
      _activePopup.value = {
        'status': status,
        'orderId': orderId,
        'orderNumber': orderNumber,
        'title': title,
        'message': message,
        'gifPath': gifPath,
      };
    }
  }

  void _dismissPopup() {
    _activePopup.value = null;
  }

  void _addToCart(Map<String, dynamic> item) {
    final existingIndex = _cartItems.indexWhere((cartItem) => 
      (cartItem['id'] ?? cartItem['_id']) == (item['id'] ?? item['_id'])
    );

    final isNewItem = existingIndex < 0;
    
    if (existingIndex >= 0) {
      _cartItems[existingIndex]['quantity'] = (_cartItems[existingIndex]['quantity'] ?? 1) + 1;
      _cartItems.refresh();
    } else {
      _cartItems.add({
        ...item,
        'quantity': 1,
      });
    }

    // Show beautiful add to cart popup
    _showAddToCartPopup(item, isNewItem);
  }

  void _showAddToCartPopup(Map<String, dynamic> item, bool isNewItem) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                NeonTheme.neonGreen.withOpacity(0.95),
                NeonTheme.neonBlue.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: NeonTheme.neonGreen.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 48.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16.h),
              // Title
              Text(
                isNewItem ? 'Added to Cart!' : 'Cart Updated!',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              // Item Name
              Text(
                item['name'] ?? 'Item',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 16.h),
              // Cart Count Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shopping_cart_rounded, size: 18.sp, color: Colors.black),
                    SizedBox(width: 8.w),
                    Obx(() => Text(
                      '${_cartItems.length} ${_cartItems.length == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    )),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.black, width: 2),
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Continue Shopping',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _showCartBottomSheet();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'View Cart',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );

    // Auto-dismiss after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    });
  }

  void _removeFromCart(int index) {
    _cartItems.removeAt(index);
  }

  void _updateCartQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeFromCart(index);
    } else {
      _cartItems[index]['quantity'] = quantity;
      _cartItems.refresh();
    }
  }

  double get _cartTotal {
    return _cartItems.fold(0.0, (sum, item) {
      final price = (item['price'] ?? 0.0) as double;
      final quantity = (item['quantity'] ?? 1) as int;
      return sum + (price * quantity);
    });
  }

  final RxBool _isPlacingOrder = false.obs;

  Future<void> _placeOrder() async {
    if (_isPlacingOrder.value) {
      return; // Prevent multiple orders
    }

    if (_cartItems.isEmpty) {
      Get.snackbar('Error', 'Your cart is empty');
      return;
    }

    _isPlacingOrder.value = true;

    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      final memberName = authController.currentUser?.name ?? 'Member';

      if (memberId == null) {
        Get.snackbar('Error', 'Please login to place an order');
        return;
      }

      final items = _cartItems.map((item) => {
        'name': item['name'],
        'quantity': item['quantity'],
        'price': item['price'],
        'image_url': item['image_url'] ?? item['image'] ?? null,
        'description': item['description'] ?? null,
      }).toList();

      final orderData = {
        'member_id': memberId,
        'member_name': memberName,
        'items': items,
        'total_amount': _cartTotal,
        'status': 'pending',
      };

      await api.cafeApi.createOrder(orderData);

      _cartItems.clear();
      
      // Simple confirmation (not a notification - notifications come via backend to notification system)
      Get.snackbar(
        'Order Placed! 🎉',
        'Your order has been received. Check notifications for updates!',
        backgroundColor: NeonTheme.neonGreen.withOpacity(0.9),
        colorText: Colors.black,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );

      _fetchMyOrders();
      _tabController.animateTo(1); // Switch to My Orders tab
    } catch (e) {
      Get.snackbar('Error', 'Failed to place order: $e');
    } finally {
      _isPlacingOrder.value = false;
    }
  }

  List<dynamic> get _filteredMenuItems {
    var filtered = _menuItems.toList();

    // Category filter
    if (_selectedCategory.value != 'all') {
      filtered = filtered.where((item) {
        final category = (item['category'] ?? '').toString().toLowerCase();
        return category == _selectedCategory.value.toLowerCase();
      }).toList();
    }

    // Search filter
    if (_searchQuery.value.isNotEmpty) {
      final query = _searchQuery.value.toLowerCase();
      filtered = filtered.where((item) {
        final name = (item['name'] ?? '').toString().toLowerCase();
        final description = (item['description'] ?? '').toString().toLowerCase();
        return name.contains(query) || description.contains(query);
      }).toList();
    }

    return filtered;
  }

  List<String> get _categories {
    final categories = <String>['all'];
    for (var item in _menuItems) {
      final category = (item['category'] ?? '').toString().toLowerCase();
      if (category.isNotEmpty && !categories.contains(category)) {
        categories.add(category);
      }
    }
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
          children: [
            // Aesthetic Header - Full Width
            Container(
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
                      Icons.restaurant_menu_rounded,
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
                          'NUTRICAFE',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Healthy meals, delivered fresh',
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
            
            // Tab Bar - Custom 50/50 Split with Full Container Highlighting
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20.w),
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Obx(() => Row(
                children: [
                  // Menu Tab - 50% width with proper spacing
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _tabController.animateTo(0),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
                        margin: EdgeInsets.only(right: 4.w),
                        decoration: BoxDecoration(
                          gradient: _currentTab.value == 0
                              ? LinearGradient(
                                  colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                                )
                              : null,
                          color: _currentTab.value == 0 ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(
                          child: Text(
                            'Menu',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: _currentTab.value == 0
                                  ? Colors.black
                                  : NeonTheme.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // My Orders Tab - 50% width with proper spacing
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _tabController.animateTo(1),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
                        margin: EdgeInsets.only(left: 4.w),
                        decoration: BoxDecoration(
                          gradient: _currentTab.value == 1
                              ? LinearGradient(
                                  colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                                )
                              : null,
                          color: _currentTab.value == 1 ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(
                          child: Text(
                            'My Orders (${_myOrders.length})',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: _currentTab.value == 1
                                  ? Colors.black
                                  : NeonTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )),
            ),
            
            SizedBox(height: 16.h),
            
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  RefreshIndicator(
                    onRefresh: _fetchMenu,
                    color: NeonTheme.neonGreen,
                    child: _buildMenuTabContent(),
                  ),
                  RefreshIndicator(
                    onRefresh: () => _fetchMyOrders(),
                    color: NeonTheme.neonGreen,
                    child: _buildOrdersTabContent(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
          
          // Order Status Popup - Shown when order status changes
          Obx(() {
            final popupData = _activePopup.value;
            if (popupData == null) return const SizedBox.shrink();
            
            return CafeOrderStatusPopup(
              title: popupData['title'] ?? '',
              message: popupData['message'] ?? '',
              gifAssetPath: popupData['gifPath'] ?? '',
              onTap: () {
                // Navigate to My Orders tab when popup is tapped
                _tabController.animateTo(1);
              },
              onDismiss: _dismissPopup,
            );
          }),
        ],
      ),

      // Cart FAB
      floatingActionButton: Obx(() => _cartItems.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showCartBottomSheet(),
              backgroundColor: NeonTheme.neonGreen,
              icon: Stack(
                children: [
                  Icon(Icons.shopping_cart_rounded, color: Colors.black),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_cartItems.length}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              label: Text(
                'Cart • ₹${_cartTotal.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : const SizedBox.shrink()),
    );
  }

  Widget _buildMenuTabContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          
          // Search Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: NeonTheme.bgCard,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: NeonTheme.bgCardLight),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: NeonTheme.textSecondary, size: 20.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    onChanged: (value) => _searchQuery.value = value,
                    style: NeonTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Search food items...',
                      hintStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Category Filter
          SizedBox(
            height: 40.h,
            child: Obx(() {
              final categories = _categories;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = _selectedCategory.value.toLowerCase() == category.toLowerCase();
                  return GestureDetector(
                    onTap: () {
                      _selectedCategory.value = category;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(right: 10.w),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                              )
                            : null,
                        color: isSelected ? null : NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : NeonTheme.bgCardLight,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          category == 'all' ? 'All' : category.toString().toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.black : NeonTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          SizedBox(height: 20.h),

          // Menu Items Grid
          Obx(() {
            if (_isLoading.value) {
              return Container(
                height: 400.h,
                alignment: Alignment.center,
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              );
            }

            if (_filteredMenuItems.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 60.h),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.restaurant_menu_rounded, size: 48.sp, color: NeonTheme.textTertiary),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No items found',
                      style: NeonTheme.titleMedium.copyWith(color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
              ),
              itemCount: _filteredMenuItems.length,
              itemBuilder: (context, index) => _buildMenuItemCard(_filteredMenuItems[index]),
            );
          }),
          
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildOrdersTabContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Obx(() {
        if (_isLoadingOrders.value) {
          return Container(
            height: 400.h,
            alignment: Alignment.center,
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        if (_myOrders.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 60.h),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.shopping_bag_outlined, size: 48.sp, color: NeonTheme.textTertiary),
                ),
                SizedBox(height: 16.h),
                Text(
                  'No orders yet',
                  style: NeonTheme.titleMedium.copyWith(color: NeonTheme.textSecondary),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Place your first order from the Menu tab!',
                  style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textTertiary),
                ),
              ],
            ),
          );
        }

        return Column(
          children: _myOrders.map((order) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: _buildOrderCard(order),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _buildMenuItemCard(Map<String, dynamic> item) {
    final name = item['name'] ?? 'Item';
    final price = (item['price'] ?? 0.0) as double;
    final description = item['description'] ?? 'Delicious and healthy meal.';
    // Support both images array and image_url for backward compatibility
    final images = item['images'] != null && item['images'] is List
        ? List<String>.from(item['images'])
        : (item['image_url'] != null || item['image'] != null
            ? [item['image_url'] ?? item['image']]
            : <String>[]);
    final imageUrl = images.isNotEmpty ? images[0] : null;
    final category = item['category'] ?? '';
    final calories = item['calories'] ?? item['calorie'] ?? 0;
    final protein = item['protein'] ?? 0;

    return GestureDetector(
      onTap: () async {
        final result = await Get.toNamed(AppRoutes.memberCafeProductDetail, arguments: item);
        if (result != null && result is Map<String, dynamic>) {
          _addToCart(result);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: NeonTheme.bgCardLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: NeonTheme.bgCardLight,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: imageUrl != null && imageUrl.toString().isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16.r),
                          topRight: Radius.circular(16.r),
                        ),
                        child: Image.network(
                          imageUrl.toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
                        ),
                      )
                    : _buildPlaceholderImage(),
              ),
            ),

            // Content Section - Properly Structured
            Expanded(
              flex: 2,
              child: Container(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Name
                    Text(
                      name,
                      style: NeonTheme.titleMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    // Description
                    Expanded(
                      child: Text(
                        description,
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 11.sp,
                          color: NeonTheme.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    // Nutrition Info
                    if (calories > 0 || protein > 0)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCardLight.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (calories > 0) ...[
                              Icon(Icons.local_fire_department_rounded, size: 12.sp, color: NeonTheme.textTertiary),
                              SizedBox(width: 4.w),
                              Flexible(
                                child: Text(
                                  '${calories} kcal',
                                  style: NeonTheme.labelSmall.copyWith(
                                    fontSize: 10.sp,
                                    color: NeonTheme.textTertiary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (protein > 0) SizedBox(width: 8.w),
                            ],
                            if (protein > 0) ...[
                              Icon(Icons.fitness_center_rounded, size: 12.sp, color: NeonTheme.textTertiary),
                              SizedBox(width: 4.w),
                              Text(
                                '${protein}g',
                                style: NeonTheme.labelSmall.copyWith(
                                  fontSize: 10.sp,
                                  color: NeonTheme.textTertiary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    SizedBox(height: 10.h),
                    // Price and Add Button - Properly Contained in Container
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Price Container
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: NeonTheme.neonGreen.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '₹${price.toStringAsFixed(0)}',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                color: NeonTheme.neonGreen,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        // Add Button Container
                        GestureDetector(
                          onTap: () => _addToCart(item),
                          child: Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                              ),
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: [
                                BoxShadow(
                                  color: NeonTheme.neonGreen.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.black,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: NeonTheme.bgCardLight,
      child: Center(
        child: Icon(
          Icons.restaurant_rounded,
          size: 40.sp,
          color: NeonTheme.textSecondary,
        ),
      ),
    );
  }


  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderId = order['id'] ?? order['_id'] ?? 'N/A';
    final orderNumber = order['order_number'] ?? 'ORD-${orderId.toString().substring(0, 8)}';
    final status = order['status'] ?? 'pending';
    final total = (order['total'] ?? order['total_amount'] ?? 0.0) as double;
    final items = order['items'] ?? [];
    final orderTime = order['created_at'] ?? order['order_time'] ?? '';

    Color statusColor = NeonTheme.neonYellow;
    IconData statusIcon = Icons.pending_rounded;
    String statusText = 'Pending';

    switch (status) {
      case 'preparing':
        statusColor = NeonTheme.neonBlue;
        statusIcon = Icons.restaurant_rounded;
        statusText = 'Preparing';
        break;
      case 'ready':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.check_circle_rounded;
        statusText = 'Ready';
        break;
      case 'completed':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.done_all_rounded;
        statusText = 'Completed';
        break;
      case 'cancelled':
        statusColor = NeonTheme.neonRed;
        statusIcon = Icons.cancel_rounded;
        statusText = 'Cancelled';
        break;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      orderNumber,
                      style: NeonTheme.titleLarge.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (orderTime.isNotEmpty)
                      Text(
                        DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.tryParse(orderTime) ?? DateTime.now()),
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 16.sp),
                    SizedBox(width: 6.w),
                    Text(
                      statusText,
                      style: NeonTheme.labelSmall.copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Items
          ...items.map<Widget>((item) {
            final itemName = item['name'] ?? 'Item';
            final itemQuantity = item['quantity'] ?? 1;
            final itemPrice = (item['price'] ?? 0.0) as double;
            final itemTotal = itemQuantity * itemPrice;
            final itemImageUrl = item['image_url'] ?? item['image'] ?? null;
            final itemDescription = item['description'] ?? '';

            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item Image
                  if (itemImageUrl != null && itemImageUrl.toString().isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        itemImageUrl.toString(),
                        width: 50.w,
                        height: 50.w,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 50.w,
                          height: 50.w,
                          color: NeonTheme.bgCardLight,
                          child: Icon(Icons.restaurant_rounded, size: 20.sp, color: NeonTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 50.w,
                      height: 50.w,
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCardLight,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(Icons.restaurant_rounded, size: 20.sp, color: NeonTheme.textSecondary),
                    ),
                  SizedBox(width: 12.w),
                  // Item Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${itemQuantity}x $itemName',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (itemDescription.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            itemDescription,
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: NeonTheme.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Item Total
                  Text(
                    '₹${itemTotal.toStringAsFixed(0)}',
                    style: NeonTheme.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: NeonTheme.neonGreen,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

          Divider(color: NeonTheme.bgCardLight, height: 20.h),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: NeonTheme.titleMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(0)}',
                style: NeonTheme.headlineSmall.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: NeonTheme.neonGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCartBottomSheet() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: NeonTheme.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Cart',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  Expanded(
                    child: Obx(() => _cartItems.isEmpty
                        ? Center(
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 24,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(24.w),
                                    decoration: BoxDecoration(
                                      color: NeonTheme.neonOrange.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.shopping_cart_outlined,
                                      size: 80.sp,
                                      color: NeonTheme.neonOrange,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  Text(
                                    'Your cart is empty',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Add delicious items to get started!',
                                    style: NeonTheme.bodyMedium.copyWith(
                                      color: NeonTheme.textSecondary,
                                      fontSize: 14.sp,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 24.h),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Get.back();
                                      _tabController.animateTo(0);
                                    },
                                    icon: Icon(Icons.restaurant_menu_rounded, size: 20.sp),
                                    label: Text(
                                      'Browse Menu',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.neonGreen,
                                      foregroundColor: Colors.black,
                                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: Column(
                              children: [
                            ...List.generate(_cartItems.length, (index) {
                              final item = _cartItems[index];
                              return PremiumCard(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.all(12.w),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'] ?? 'Item',
                                            style: NeonTheme.titleMedium.copyWith(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            '₹${(item['price'] ?? 0.0).toStringAsFixed(0)} each',
                                            style: NeonTheme.bodySmall.copyWith(
                                              fontSize: 12.sp,
                                              color: NeonTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () => _updateCartQuantity(
                                            index,
                                            (item['quantity'] ?? 1) - 1,
                                          ),
                                          icon: Icon(Icons.remove_circle_outline_rounded, color: NeonTheme.neonRed),
                                        ),
                                        Text(
                                          '${item['quantity'] ?? 1}',
                                          style: NeonTheme.titleMedium.copyWith(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => _updateCartQuantity(
                                            index,
                                            (item['quantity'] ?? 1) + 1,
                                          ),
                                          icon: Icon(Icons.add_circle_outline_rounded, color: NeonTheme.neonGreen),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                            SizedBox(height: 16.h),
                            Divider(color: NeonTheme.bgCardLight),
                            SizedBox(height: 16.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: NeonTheme.titleLarge.copyWith(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '₹${_cartTotal.toStringAsFixed(0)}',
                                  style: NeonTheme.headlineSmall.copyWith(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w900,
                                    color: NeonTheme.neonGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            SizedBox(
                              width: double.infinity,
                              child: Obx(() => ElevatedButton(
                                onPressed: _isPlacingOrder.value ? null : _placeOrder,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonGreen,
                                  foregroundColor: Colors.black,
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  elevation: 0,
                                ),
                                child: _isPlacingOrder.value
                                    ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 20.w,
                                            height: 20.h,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Text(
                                            'Placing Order...',
                                            style: NeonTheme.titleLarge.copyWith(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        'Place Order',
                                        style: NeonTheme.titleLarge.copyWith(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                        ),
                                      ),
                              )),
                            ),
                              ],
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

extension SliverWidget on Widget {
  Widget get sliver => SliverToBoxAdapter(child: this);
}
