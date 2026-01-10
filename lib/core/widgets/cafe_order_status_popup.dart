import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../theme/neon_theme.dart';

enum PopupSize { minimized, normal, enlarged }

class CafeOrderStatusPopup extends StatefulWidget {
  final String title;
  final String message;
  final String gifAssetPath;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const CafeOrderStatusPopup({
    super.key,
    required this.title,
    required this.message,
    required this.gifAssetPath,
    this.onTap,
    this.onDismiss,
  });

  @override
  State<CafeOrderStatusPopup> createState() => _CafeOrderStatusPopupState();
}

class _CafeOrderStatusPopupState extends State<CafeOrderStatusPopup> with SingleTickerProviderStateMixin {
  PopupSize _size = PopupSize.normal;
  bool _isVisible = true;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSize() {
    setState(() {
      if (_size == PopupSize.minimized) {
        _size = PopupSize.normal;
      } else if (_size == PopupSize.normal) {
        _size = PopupSize.enlarged;
      } else {
        _size = PopupSize.minimized;
      }
    });
  }

  void _minimize() {
    setState(() {
      _size = PopupSize.minimized;
    });
  }

  void _dismiss() {
    _animationController.reverse().then((_) {
      setState(() {
        _isVisible = false;
      });
      widget.onDismiss?.call();
    });
  }

  double get _popupWidth {
    switch (_size) {
      case PopupSize.minimized:
        return 80.w;
      case PopupSize.normal:
        return 300.w;
      case PopupSize.enlarged:
        return Get.width * 0.85;
    }
  }

  double get _popupHeight {
    switch (_size) {
      case PopupSize.minimized:
        return 80.w;
      case PopupSize.normal:
        return 200.h;
      case PopupSize.enlarged:
        return Get.height * 0.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: 20.h),
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                width: _popupWidth,
                height: _popupHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonOrange.withOpacity(0.95),
                      NeonTheme.neonYellow.withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: NeonTheme.neonOrange.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: NeonTheme.neonOrange.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: _size == PopupSize.minimized
                    ? _buildMinimizedView()
                    : _buildExpandedView(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimizedView() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: Stack(
        children: [
          Center(
            child: Image.asset(
              widget.gifAssetPath,
              width: 60.w,
              height: 60.w,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.restaurant_rounded,
                  size: 40.sp,
                  color: Colors.black,
                );
              },
            ),
          ),
          Positioned(
            top: 4.h,
            right: 4.w,
            child: GestureDetector(
              onTap: _toggleSize,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.expand_more_rounded,
                  size: 16.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          Positioned(
            top: 4.h,
            left: 4.w,
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 16.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedView() {
    return Stack(
      children: [
        // Content
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // GIF Animation
              Expanded(
                flex: _size == PopupSize.enlarged ? 3 : 2,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image.asset(
                      widget.gifAssetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(
                            Icons.restaurant_rounded,
                            size: 60.sp,
                            color: Colors.black,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              // Title
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: _size == PopupSize.enlarged ? 20.sp : 16.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 6.h),
              // Message
              Text(
                widget.message,
                style: TextStyle(
                  fontSize: _size == PopupSize.enlarged ? 14.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
                maxLines: _size == PopupSize.enlarged ? 3 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Control Buttons
        Positioned(
          top: 8.h,
          right: 8.w,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Minimize/Enlarge Button
              GestureDetector(
                onTap: _toggleSize,
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    _size == PopupSize.enlarged
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 18.sp,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              // Close Button
              GestureDetector(
                onTap: _dismiss,
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
