import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/neon_theme.dart';

class ServiceCard extends StatelessWidget {
  final String serviceType;
  final String displayName;
  final bool isSelected;
  final VoidCallback onTap;
  final String? imageAsset;
  final String? imageUrl;

  const ServiceCard({
    super.key,
    required this.serviceType,
    required this.displayName,
    required this.isSelected,
    required this.onTap,
    this.imageAsset,
    this.imageUrl,
  });

  String _getServiceImageUrl(String serviceType) {
    // Map service types to Unsplash images
    final serviceLower = serviceType.toLowerCase();
    if (serviceLower.contains('swimming')) {
      return 'https://images.unsplash.com/photo-1571902943202-507ec2618e8f?w=800&h=600&fit=crop';
    } else if (serviceLower.contains('spa')) {
      return 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800&h=600&fit=crop';
    } else if (serviceLower.contains('massage')) {
      return 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800&h=600&fit=crop';
    } else if (serviceLower.contains('physiotherapy') || serviceLower.contains('physio')) {
      return 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&h=600&fit=crop';
    } else if (serviceLower.contains('personal training') || serviceLower.contains('training')) {
      return 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&h=600&fit=crop';
    } else if (serviceLower.contains('nutrition')) {
      return 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=800&h=600&fit=crop';
    } else {
      // Default gym image
      return 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&h=600&fit=crop';
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrlToUse = imageUrl ?? _getServiceImageUrl(serviceType);
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 120.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? NeonTheme.neonGreen
                : Colors.white.withOpacity(0.1),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: NeonTheme.neonGreen.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image - Use online image first, fallback to asset, then gradient
              imageAsset != null
                  ? Image.asset(
                      imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImageWidget(imageUrlToUse);
                      },
                    )
                  : _buildImageWidget(imageUrlToUse),
              // Dark Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(isSelected ? 0.3 : 0.5),
                      Colors.black.withOpacity(isSelected ? 0.6 : 0.8),
                    ],
                  ),
                ),
              ),
              // Selection Overlay
              if (isSelected)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonGreen.withOpacity(0.3),
                        NeonTheme.neonBlue.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              // Content
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Selection Indicator
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? NeonTheme.neonGreen
                              : Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                color: Colors.black,
                                size: 16.sp,
                              )
                            : null,
                      ),
                    ),
                    // Service Name
                    Text(
                      displayName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.8),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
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
      ),
    );
  }

  Widget _buildImageWidget(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              NeonTheme.neonBlue.withOpacity(0.3),
              NeonTheme.neonGreen.withOpacity(0.3),
            ],
          ),
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: NeonTheme.neonGreen,
            strokeWidth: 2,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              NeonTheme.neonBlue.withOpacity(0.6),
              NeonTheme.neonGreen.withOpacity(0.6),
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.fitness_center_rounded,
            size: 40.sp,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}
