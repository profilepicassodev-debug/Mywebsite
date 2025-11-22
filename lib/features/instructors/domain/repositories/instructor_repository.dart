import 'package:dartz/dartz.dart';
import 'package:thexl_gym/core/error/failures.dart';
import 'package:thexl_gym/features/instructors/data/models/instructor_model.dart';

abstract class InstructorRepository {
  // Get instructor by ID
  Future<Either<Failure, Instructor>> getInstructor(String instructorId);
  
  // Get all instructors
  Future<Either<Failure, List<Instructor>>> getInstructors({
    List<String>? excludeIds,
    int limit = 10,
    String? searchQuery,
  });
  
  // Get featured instructors
  Future<Either<Failure, List<Instructor>>> getFeaturedInstructors({
    int limit = 5,
  });
  
  // Get instructors by specialty
  Future<Either<Failure, List<Instructor>>> getInstructorsBySpecialty({
    required String specialty,
    int limit = 10,
  });
  
  // Search instructors by name or specialty
  Future<Either<Failure, List<Instructor>>> searchInstructors({
    required String query,
    int limit = 10,
  });
  
  // Get instructor's upcoming classes
  Future<Either<Failure, List<Map<String, dynamic>>>> getInstructorSchedule({
    required String instructorId,
    DateTime? startDate,
    DateTime? endDate,
  });
  
  // Get instructor's availability
  Future<Either<Failure, List<Map<String, dynamic>>>> getInstructorAvailability({
    required String instructorId,
  });
  
  // Follow/Unfollow instructor
  Future<Either<Failure, void>> toggleFollowInstructor({
    required String instructorId,
    required String memberId,
    required bool isFollowing,
  });
  
  // Check if member is following instructor
  Future<Either<Failure, bool>> isFollowingInstructor({
    required String instructorId,
    required String memberId,
  });
  
  // Get member's followed instructors
  Future<Either<Failure, List<Instructor>>> getFollowedInstructors({
    required String memberId,
  });
  
  // Rate instructor
  Future<Either<Failure, void>> rateInstructor({
    required String instructorId,
    required String memberId,
    required double rating,
    String? review,
  });
  
  // Get instructor reviews
  Future<Either<Failure, List<Map<String, dynamic>>>> getInstructorReviews({
    required String instructorId,
    int limit = 10,
    String? lastReviewId,
  });
  
  // Report instructor
  Future<Either<Failure, void>> reportInstructor({
    required String instructorId,
    required String memberId,
    required String reason,
    String? details,
  });
  
  // Get instructor stats
  Future<Either<Failure, Map<String, dynamic>>> getInstructorStats({
    required String instructorId,
  });
  
  // Get instructor's top classes
  Future<Either<Failure, List<Map<String, dynamic>>>> getInstructorTopClasses({
    required String instructorId,
    int limit = 5,
  });
  
  // Get instructor's certifications
  Future<Either<Failure, List<Map<String, dynamic>>>> getInstructorCertifications({
    required String instructorId,
  });
  
  // Update instructor profile (admin only)
  Future<Either<Failure, void>> updateInstructorProfile({
    required String instructorId,
    required Map<String, dynamic> updates,
  });
}
