import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/widgets/premium_card.dart';

class MemberStorePage extends StatefulWidget {
  const MemberStorePage({super.key});

  @override
  State<MemberStorePage> createState() => _MemberStorePageState();
}

class _MemberStorePageState extends State<MemberStorePage> {
  final RxList<dynamic> _products = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxString _selectedCategory = 'all'.obs;
  final TextEditingController _searchController = TextEditingController();
  final PageController _carouselController = PageController();
  int _currentCarouselIndex = 0;
  Timer? _carouselTimer;

  // Sample banner data for carousel
  final List<Map<String, dynamic>> _banners = [
    {
      'title': 'Summer Sale',
      'description': 'Get 30% off on all supplements',
      'offer': '30% OFF',
      'image': 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
    },
    {
      'title': 'New Arrivals',
      'description': 'Check out our latest merchandise',
      'offer': 'NEW',
      'image': 'https://images.unsplash.com/photo-1571902943202-507ec2618e8f?w=800',
    },
    {
      'title': 'Protein Power',
      'description': 'Premium protein supplements',
      'offer': 'BEST SELLER',
      'image': 'https://images.unsplash.com/photo-1605296867304-46d5465a13f1?w=800',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _startCarouselTimer();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _carouselController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselController.hasClients && _banners.isNotEmpty) {
        final nextIndex = (_currentCarouselIndex + 1) % _banners.length;
        _carouselController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _fetchProducts() async {
    _isLoading.value = true;
    try {
      final response = await api.merchandiseApi.getProducts();
      List<dynamic> productsList = [];
      if (response is List) {
        productsList = response.map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final data = responseMap['data'];
        if (data != null && data is List) {
          productsList = data.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      // Add placeholder images if not present
      for (var product in productsList) {
        if (product['image_url'] == null && product['image'] == null) {
          // Use placeholder images from online library
          final imageIndex = Random().nextInt(10);
          product['image_url'] = 'https://images.unsplash.com/photo-${1571019613454 + imageIndex}?w=400&h=400&fit=crop';
        }
      }
      
      _products.value = productsList;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products: $e');
      _products.value = [];
    } finally {
      _isLoading.value = false;
    }
  }

  List<dynamic> get _filteredProducts {
    var filtered = _products.toList();
    
    if (_selectedCategory.value != 'all') {
      filtered = filtered.where((p) => 
        (p['category'] ?? '').toString().toLowerCase() == _selectedCategory.value.toLowerCase()
      ).toList();
    }
    
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((p) => 
        (p['name'] ?? '').toString().toLowerCase().contains(query) ||
        (p['description'] ?? '').toString().toLowerCase().contains(query)
      ).toList();
    }
    
    return filtered;
  }

  List<String> get _categories {
    final cats = <String>{'all'};
    for (var product in _products) {
      final cat = product['category']?.toString();
      if (cat != null && cat.isNotEmpty) {
        cats.add(cat);
      }
    }
    return cats.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return RefreshIndicator(
          onRefresh: _fetchProducts,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonOrange.withOpacity(0.3),
                        NeonTheme.neonYellow.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonOrange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.shopping_bag_rounded,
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
                              'STORE',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Shop supplements & merchandise',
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

              // Banner Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Special Offers',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      SizedBox(
                        height: 180.h,
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _carouselController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentCarouselIndex = index;
                                });
                              },
                              itemCount: _banners.length,
                              itemBuilder: (context, index) {
                                return _buildBannerCard(_banners[index]);
                              },
                            ),
                            // Page Indicators
                            Positioned(
                              bottom: 12.h,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  _banners.length,
                                  (index) => GestureDetector(
                                    onTap: () => _carouselController.animateToPage(
                                      index,
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    ),
                                    child: Container(
                                      width: _currentCarouselIndex == index ? 24.w : 8.w,
                                      height: 8.h,
                                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                                      decoration: BoxDecoration(
                                        color: _currentCarouselIndex == index
                                            ? NeonTheme.neonGreen
                                            : Colors.white.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(4.r),
                                      ),
                                    ),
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
              ),

              // Search Bar and Filter in One Row
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Semantics(
                            identifier: 'store_search',
                            label: 'Search products',
                            child: TextField(
                              key: const Key('store_search'),
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Search products...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              border: InputBorder.none,
                              icon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary, size: 24.sp),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(Icons.clear_rounded, color: NeonTheme.textSecondary, size: 20.sp),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: DropdownButton<String>(
                          value: _selectedCategory.value,
                          onChanged: (value) => _selectedCategory.value = value ?? 'all',
                          underline: const SizedBox(),
                          dropdownColor: NeonTheme.bgCard,
                          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
                          icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                          items: _categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category.toUpperCase()),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Products Grid
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                sliver: Obx(() {
                  final filtered = _filteredProducts;
                  
                  if (filtered.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_bag_outlined,
                              size: 64.sp, color: NeonTheme.textTertiary),
                            SizedBox(height: 16.h),
                            Text(
                              'No products found',
                              style: NeonTheme.bodyMedium.copyWith(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16.h,
                      crossAxisSpacing: 16.w,
                      childAspectRatio: 0.7,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = filtered[index];
                        return _buildProductCard(product);
                      },
                      childCount: filtered.length,
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildBannerCard(Map<String, dynamic> banner) {
    return Container(
      margin: EdgeInsets.only(right: 12.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          children: [
            // Background Image
            Image.network(
              banner['image'] ?? 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: NeonTheme.bgCardLight,
                  child: Icon(Icons.image_rounded, size: 48.sp, color: NeonTheme.textTertiary),
                );
              },
            ),
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    NeonTheme.neonBlue.withOpacity(0.7),
                    NeonTheme.neonPurple.withOpacity(0.8),
                  ],
                ),
              ),
            ),
            // Content
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (banner['offer'] != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonYellow,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        banner['offer'],
                        style: NeonTheme.labelMedium.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const Spacer(),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          banner['title'] ?? 'Special Offer',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontSize: 18.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          banner['description'] ?? 'Check out our latest deals',
                          style: NeonTheme.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13.sp,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    final name = product['name'] ?? 'Product';
    final price = (product['price'] ?? 0) as num;
    final imageUrl = product['image_url'] ?? product['image'] ?? 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400';
    final stock = (product['stock_quantity'] ?? 0) as int;
    final category = product['category'] ?? '';
    final isOutOfStock = stock <= 0;
    final discount = product['discount'] ?? 0;
    final originalPrice = discount > 0 ? price / (1 - discount / 100) : null;

    return GestureDetector(
      onTap: () {
        if (isOutOfStock) {
          Get.snackbar('Out of Stock', 'This product is currently unavailable');
          return;
        }
        _showProductDetails(product);
      },
      child: PremiumCard(
        padding: EdgeInsets.zero,
        borderRadius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                    child: Image.network(
                      imageUrl.toString(),
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: NeonTheme.bgCardLight,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                  : null,
                              color: NeonTheme.neonGreen,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: NeonTheme.bgCardLight,
                          child: Icon(Icons.shopping_bag_rounded, 
                            size: 40.sp, color: NeonTheme.textTertiary),
                        );
                      },
                    ),
                  ),
                  // Discount Badge
                  if (discount > 0)
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonRed,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          '${discount.toStringAsFixed(0)}% OFF',
                          style: NeonTheme.labelSmall.copyWith(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  // Out of Stock Overlay
                  if (isOutOfStock)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                      ),
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: NeonTheme.error,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            'OUT OF STOCK',
                            style: NeonTheme.labelSmall.copyWith(
                              fontSize: 10.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Category Badge
                  if (category.isNotEmpty)
                    Positioned(
                      top: 8.h,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          category.toUpperCase(),
                          style: NeonTheme.labelSmall.copyWith(
                            fontSize: 9.sp,
                            color: NeonTheme.neonGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: NeonTheme.titleMedium.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Text(
                              '₹${price.toStringAsFixed(0)}',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: NeonTheme.neonGreen,
                                height: 1.2,
                              ),
                            ),
                            if (originalPrice != null) ...[
                              SizedBox(width: 8.w),
                              Text(
                                '₹${originalPrice.toStringAsFixed(0)}',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    if (!isOutOfStock)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_shopping_cart_rounded, 
                              color: NeonTheme.neonGreen, size: 16.sp),
                            SizedBox(width: 6.w),
                            Text(
                              'Add to Cart',
                              style: NeonTheme.labelMedium.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.neonGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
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

  void _showProductDetails(dynamic product) {
    final name = product['name'] ?? 'Product';
    final price = (product['price'] ?? 0) as num;
    final description = product['description'] ?? 'No description available';
    final stock = (product['stock_quantity'] ?? 0) as int;
    final imageUrl = product['image_url'] ?? product['image'] ?? 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400';

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.8),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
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
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            // Image
            Container(
              height: 250.h,
              width: double.infinity,
              margin: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: NeonTheme.bgCardLight,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.network(
                  imageUrl.toString(),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.shopping_bag_rounded, 
                      size: 64.sp, color: NeonTheme.textTertiary);
                  },
                ),
              ),
            ),
            // Details
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: NeonTheme.headlineMedium.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    '₹${price.toStringAsFixed(0)}',
                    style: NeonTheme.headlineSmall.copyWith(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w900,
                      color: NeonTheme.neonGreen,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Description',
                    style: NeonTheme.titleMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    description,
                    style: NeonTheme.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      color: NeonTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Icon(Icons.inventory_2_rounded, 
                        color: NeonTheme.textSecondary, size: 18.sp),
                      SizedBox(width: 8.w),
                      Text(
                        'Stock: $stock',
                        style: NeonTheme.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: stock > 0 ? () {
                        Get.snackbar('Added to Cart', '$name added to cart');
                        Get.back();
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        stock > 0 ? 'Add to Cart' : 'Out of Stock',
                        style: NeonTheme.titleMedium.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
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
