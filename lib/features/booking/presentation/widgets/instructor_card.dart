import 'package:flutter/material.dart';

class InstructorCard extends StatelessWidget {
  final String name;
  final String specialty;
  final String? imageUrl;
  final double rating;
  final int numRatings;
  final VoidCallback? onTap;

  const InstructorCard({
    Key? key,
    required this.name,
    required this.specialty,
    this.imageUrl,
    this.rating = 4.8,
    this.numRatings = 0,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Instructor image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[200],
              ),
              child: imageUrl == null
                  ? const Icon(
                      Icons.person,
                      size: 30,
                      color: Colors.grey,
                    )
                  : null,
            ),
            
            const SizedBox(width: 16),
            
            // Instructor info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    specialty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  if (numRatings > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildRatingStars(rating),
                        const SizedBox(width: 4),
                        Text(
                          '($numRatings)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            // View profile button
            if (onTap != null) ...[
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildRatingStars(double rating) {
    final fullStars = rating.floor();
    final hasHalfStar = rating - fullStars >= 0.5;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 5; i++)
          Icon(
            i < fullStars
                ? Icons.star
                : i == fullStars && hasHalfStar
                    ? Icons.star_half
                    : Icons.star_border,
            size: 16,
            color: Colors.amber,
          ),
      ],
    );
  }
}
