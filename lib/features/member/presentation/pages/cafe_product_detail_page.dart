import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;
  
  const CafeProductDetailPage({super.key, required this.product});

  @override
  State<CafeProductDetailPage> createState() => _CafeProductDetailPageState();
}

class _CafeProductDetailPageState extends State<CafeProductDetailPage> {
  int _quantity = 1;
  final PageController _imagePageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.product['name'] ?? 'Item';
    final price = (widget.product['price'] ?? 0.0) as double;
    final description = widget.product['description'] ?? 'Delicious and healthy meal option.';
    // Support both images array and image_url for backward compatibility
    final images = (widget.product['images'] != null && widget.product['images'] is List
        ? List<String>.from(widget.product['images'])
        : (widget.product['image_url'] != null || widget.product['image'] != null
            ? [widget.product['image_url'] ?? widget.product['image']] as List<String>
            : <String>[])) as List<String>;
    final imageUrl = images.isNotEmpty ? images[0] : null;
    final category = widget.product['category'] ?? '';
    final calories = widget.product['calories'] ?? widget.product['calorie'] ?? 0;
    final protein = widget.product['protein'] ?? 0;
    final carbs = widget.product['carbs'] ?? widget.product['carbohydrates'] ?? 0;
    final fat = widget.product['fat'] ?? 0;
    final fiber = widget.product['fiber'] ?? 0;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Aesthetic Header - Full Width (NutriCafe Style)
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                    onPressed: () => Get.back(),
                  ),
                  SizedBox(width: 8.w),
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
                          'PRODUCT DETAILS',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Detailed information about your selection',
                          style: NeonTheme.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: NeonTheme.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Carousel (if multiple images) or single image
                    images.length > 1
                        ? _buildImageCarousel(images, 300.h)
                        : Container(
                            height: 300.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCardLight,
                            ),
                            child: imageUrl != null && imageUrl.toString().isNotEmpty
                                ? Image.network(
                                    imageUrl.toString(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
                                  )
                                : _buildPlaceholderImage(),
                          ),

                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Badge
                          if (category.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                category.toString().toUpperCase(),
                                style: NeonTheme.labelSmall.copyWith(
                                  color: NeonTheme.neonOrange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                          SizedBox(height: 12.h),

                          // Name
                          Text(
                            name,
                            style: NeonTheme.headlineLarge.copyWith(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // Price
                          Text(
                            '₹${price.toStringAsFixed(0)}',
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w900,
                              color: NeonTheme.neonGreen,
                            ),
                          ),

                          SizedBox(height: 20.h),

                          // Description
                          Text(
                            'Description',
                            style: NeonTheme.titleLarge.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: NeonTheme.bgCardLight),
                            ),
                            child: Text(
                              description,
                              style: NeonTheme.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                height: 1.6,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ),

                          SizedBox(height: 24.h),

                          // Nutrition Values
                          Text(
                            'Nutrition Information',
                            style: NeonTheme.titleLarge.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: NeonTheme.bgCardLight),
                            ),
                            child: Column(
                              children: [
                                _buildNutritionRow('Calories', '${calories} kcal', Icons.local_fire_department_rounded, NeonTheme.neonOrange),
                                SizedBox(height: 12.h),
                                _buildNutritionRow('Protein', '${protein}g', Icons.fitness_center_rounded, NeonTheme.neonBlue),
                                SizedBox(height: 12.h),
                                _buildNutritionRow('Carbs', '${carbs}g', Icons.grain_rounded, NeonTheme.neonYellow),
                                SizedBox(height: 12.h),
                                _buildNutritionRow('Fat', '${fat}g', Icons.water_drop_rounded, NeonTheme.neonPink),
                                if (fiber > 0) ...[
                                  SizedBox(height: 12.h),
                                  _buildNutritionRow('Fiber', '${fiber}g', Icons.eco_rounded, NeonTheme.neonGreen),
                                ],
                              ],
                            ),
                          ),

                          SizedBox(height: 32.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                border: Border(
                  top: BorderSide(color: NeonTheme.bgCardLight),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Quantity Selector
                    Container(
                      decoration: BoxDecoration(
                        color: NeonTheme.bgPrimary,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: NeonTheme.bgCardLight),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove_rounded, color: NeonTheme.textPrimary, size: 20.sp),
                            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                          ),
                          Container(
                            width: 40.w,
                            alignment: Alignment.center,
                            child: Text(
                              '$_quantity',
                              style: NeonTheme.titleMedium.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.add_rounded, color: NeonTheme.textPrimary, size: 20.sp),
                            onPressed: () => setState(() => _quantity++),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 16.w),

                    // Add to Cart Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final item = {
                            ...widget.product,
                            'quantity': _quantity,
                          };
                          Get.back(result: item);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_rounded, color: Colors.black, size: 20.sp),
                            SizedBox(width: 8.w),
                            Text(
                              'Add to Cart • ₹${(price * _quantity).toStringAsFixed(0)}',
                              style: NeonTheme.titleMedium.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildImageCarousel(List<String> images, double height) {
    return Container(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _imagePageController,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemCount: images.length,
            itemBuilder: (context, index) {
              final imageUrl = images[index];
              return Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: NeonTheme.bgCardLight,
                ),
                child: imageUrl != null && imageUrl.toString().isNotEmpty
                    ? Image.network(
                        imageUrl.toString(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
                      )
                    : _buildPlaceholderImage(),
              );
            },
          ),
          // Page Indicators
          if (images.length > 1)
            Positioned(
              bottom: 12.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                  (index) => GestureDetector(
                    onTap: () => _imagePageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    ),
                    child: Container(
                      width: _currentImageIndex == index ? 24.w : 8.w,
                      height: 8.h,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        color: _currentImageIndex == index
                            ? NeonTheme.neonGreen
                            : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: NeonTheme.bgCardLight,
      child: Center(
        child: Icon(
          Icons.restaurant_rounded,
          size: 80.sp,
          color: NeonTheme.textTertiary,
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: color, size: 20.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            label,
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: NeonTheme.titleMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: NeonTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
