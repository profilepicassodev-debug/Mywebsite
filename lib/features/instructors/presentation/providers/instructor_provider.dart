import 'package:flutter/foundation.dart';
import 'package:thexl_gym/core/error/failures.dart';
import 'package:thexl_gym/features/instructors/data/models/instructor_model.dart';
import 'package:thexl_gym/features/instructors/domain/usecases/get_instructor.dart';
import 'package:thexl_gym/features/instructors/domain/usecases/get_instructors.dart';
import 'package:thexl_gym/features/instructors/domain/usecases/toggle_follow_instructor.dart';
import 'package:thexl_gym/features/instructors/domain/usecases/rate_instructor.dart';
import 'package:thexl_gym/features/instructors/domain/usecases/get_instructor_reviews.dart';

class InstructorProvider with ChangeNotifier {
  final GetInstructor getInstructor;
  final GetInstructors getInstructors;
  final ToggleFollowInstructor toggleFollowInstructor;
  final RateInstructor rateInstructor;
  final GetInstructorReviews getInstructorReviews;

  InstructorProvider({
    required this.getInstructor,
    required this.getInstructors,
    required this.toggleFollowInstructor,
    required this.rateInstructor,
    required this.getInstructorReviews,
  });

  // State
  bool _isLoading = false;
  bool _isFollowing = false;
  bool _isRating = false;
  String? _error;
  Instructor? _currentInstructor;
  List<Instructor> _instructors = [];
  List<Map<String, dynamic>> _reviews = [];
  Map<String, bool> _followingStatus = {};
  Map<String, double> _userRatings = {};

  // Getters
  bool get isLoading => _isLoading;
  bool get isFollowing => _isFollowing;
  bool get isRating => _isRating;
  String? get error => _error;
  Instructor? get currentInstructor => _currentInstructor;
  List<Instructor> get instructors => _instructors;
  List<Map<String, dynamic>> get reviews => _reviews;
  
  bool isFollowingInstructor(String instructorId) => _followingStatus[instructorId] ?? false;
  double? getUserRating(String instructorId) => _userRatings[instructorId];

  // Load instructor by ID
  Future<void> loadInstructor(String instructorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await getInstructor(instructorId);

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
        _currentInstructor = null;
      },
      (instructor) {
        _currentInstructor = instructor;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // Load multiple instructors
  Future<void> loadInstructors({
    List<String>? excludeIds,
    int limit = 10,
    String? searchQuery,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await getInstructors(
      excludeIds: excludeIds,
      limit: limit,
      searchQuery: searchQuery,
    );

    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (instructors) => _instructors = instructors,
    );

    _isLoading = false;
    notifyListeners();
  }

  // Toggle follow status for an instructor
  Future<bool> toggleFollow({
    required String instructorId,
    required String memberId,
    required bool isCurrentlyFollowing,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await toggleFollowInstructor(
      instructorId: instructorId,
      memberId: memberId,
      isFollowing: isCurrentlyFollowing,
    );

    bool success = false;
    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (_) {
        _followingStatus[instructorId] = !isCurrentlyFollowing;
        success = true;
      },
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // Rate an instructor
  Future<bool> rateInstructor({
    required String instructorId,
    required String memberId,
    required double rating,
    String? review,
  }) async {
    _isRating = true;
    _error = null;
    notifyListeners();

    final result = await rateInstructor(
      instructorId: instructorId,
      memberId: memberId,
      rating: rating,
      review: review,
    );

    bool success = false;
    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (_) {
        _userRatings[instructorId] = rating;
        success = true;
      },
    );

    _isRating = false;
    notifyListeners();
    return success;
  }

  // Load instructor reviews
  Future<void> loadInstructorReviews({
    required String instructorId,
    int limit = 10,
    String? lastReviewId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await getInstructorReviews(
      instructorId: instructorId,
      limit: limit,
      lastReviewId: lastReviewId,
    );

    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (reviews) {
        if (lastReviewId == null) {
          _reviews = reviews;
        } else {
          _reviews.addAll(reviews);
        }
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // Check if member is following an instructor
  Future<void> checkFollowingStatus({
    required String instructorId,
    required String memberId,
  }) async {
    // In a real app, this would call a use case to check following status
    // For now, we'll just set a default value
    _followingStatus[instructorId] = false;
    notifyListeners();
  }

  // Get user's rating for an instructor
  Future<void> loadUserRating({
    required String instructorId,
    required String memberId,
  }) async {
    // In a real app, this would call a use case to get the user's rating
    // For now, we'll just set a default value
    _userRatings[instructorId] = 0.0;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear current instructor
  void clearCurrentInstructor() {
    _currentInstructor = null;
    _reviews = [];
    notifyListeners();
  }

  // Helper to map failure to user-friendly message
  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return 'Server error: ${failure.message}';
    } else if (failure is NetworkFailure) {
      return 'Network error: Please check your internet connection';
    } else if (failure is UnauthorizedFailure) {
      return 'Authentication required. Please log in again.';
    } else if (failure is NotFoundFailure) {
      return 'Instructor not found';
    } else if (failure is AlreadyExistsFailure) {
      return 'You have already rated this instructor';
    } else if (failure is ValidationFailure) {
      return 'Invalid data: ${failure.message}';
    } else {
      return 'An unexpected error occurred';
    }
  }
}
