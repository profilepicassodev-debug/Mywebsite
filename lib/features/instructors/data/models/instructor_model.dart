import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:equatable/equatable.dart';

class Instructor extends Equatable {
  final String id;
  final String name;
  final String? bio;
  final String? profileImageUrl;
  final String? coverImageUrl;
  final List<String> specialties;
  final List<String> certifications;
  final double rating;
  final int reviewCount;
  final int yearsOfExperience;
  final Map<String, dynamic>? socialMedia;
  final List<String> upcomingClasses;
  final List<Map<String, dynamic>> availability;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Instructor({
    required this.id,
    required this.name,
    this.bio,
    this.profileImageUrl,
    this.coverImageUrl,
    this.specialties = const [],
    this.certifications = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.yearsOfExperience = 0,
    this.socialMedia,
    this.upcomingClasses = const [],
    this.availability = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Instructor.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Instructor(
      id: doc.id,
      name: data['name'] ?? 'Instructor',
      bio: data['bio'],
      profileImageUrl: data['profileImageUrl'],
      coverImageUrl: data['coverImageUrl'],
      specialties: List<String>.from(data['specialties'] ?? []),
      certifications: List<String>.from(data['certifications'] ?? []),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      yearsOfExperience: data['yearsOfExperience'] ?? 0,
      socialMedia: data['socialMedia'] != null 
          ? Map<String, dynamic>.from(data['socialMedia'])
          : null,
      upcomingClasses: List<String>.from(data['upcomingClasses'] ?? []),
      availability: data['availability'] != null
          ? List<Map<String, dynamic>>.from(data['availability'])
          : [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'bio': bio,
      'profileImageUrl': profileImageUrl,
      'coverImageUrl': coverImageUrl,
      'specialties': specialties,
      'certifications': certifications,
      'rating': rating,
      'reviewCount': reviewCount,
      'yearsOfExperience': yearsOfExperience,
      'socialMedia': socialMedia,
      'upcomingClasses': upcomingClasses,
      'availability': availability,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Instructor copyWith({
    String? name,
    String? bio,
    String? profileImageUrl,
    String? coverImageUrl,
    List<String>? specialties,
    List<String>? certifications,
    double? rating,
    int? reviewCount,
    int? yearsOfExperience,
    Map<String, dynamic>? socialMedia,
    List<String>? upcomingClasses,
    List<Map<String, dynamic>>? availability,
  }) {
    return Instructor(
      id: id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      specialties: specialties ?? this.specialties,
      certifications: certifications ?? this.certifications,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      socialMedia: socialMedia ?? this.socialMedia,
      upcomingClasses: upcomingClasses ?? this.upcomingClasses,
      availability: availability ?? this.availability,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // Helper methods
  String get experienceText {
    if (yearsOfExperience == 0) return 'New Instructor';
    if (yearsOfExperience == 1) return '1 year experience';
    return '$yearsOfExperience years experience';
  }

  bool get isAvailableNow {
    final now = DateTime.now();
    final currentDay = _getDayOfWeek(now.weekday);
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    return availability.any((slot) {
      if (slot['day'] != currentDay) return false;
      return _isTimeInRange(
        currentTime,
        slot['startTime'],
        slot['endTime'],
      );
    });
  }

  bool _isTimeInRange(String time, String start, String end) {
    final timeValue = _timeToMinutes(time);
    final startValue = _timeToMinutes(start);
    final endValue = _timeToMinutes(end);
    return timeValue >= startValue && timeValue <= endValue;
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1: return 'monday';
      case 2: return 'tuesday';
      case 3: return 'wednesday';
      case 4: return 'thursday';
      case 5: return 'friday';
      case 6: return 'saturday';
      case 7: return 'sunday';
      default: return '';
    }
  }

  @override
  List<Object?> get props => [id, name, rating, reviewCount];
}
