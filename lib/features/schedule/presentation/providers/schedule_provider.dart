import 'package:flutter/foundation.dart';
import 'package:thexl_gym/core/error/failures.dart';
import 'package:thexl_gym/features/schedule/domain/entities/class_schedule.dart';
import 'package:thexl_gym/features/schedule/domain/usecases/get_schedules.dart';
import 'package:thexl_gym/features/schedule/domain/usecases/book_class.dart';
import 'package:thexl_gym/features/schedule/domain/usecases/cancel_booking.dart';
import 'package:thexl_gym/features/schedule/domain/usecases/get_member_bookings.dart';

class ScheduleProvider with ChangeNotifier {
  final GetSchedules getSchedules;
  final BookClass bookClass;
  final CancelBooking cancelBooking;
  final GetMemberBookings getMemberBookings;

  ScheduleProvider({
    required this.getSchedules,
    required this.bookClass,
    required this.cancelBooking,
    required this.getMemberBookings,
  });

  // State
  bool _isLoading = false;
  bool _isBooking = false;
  String? _error;
  List<ClassSchedule> _schedules = [];
  List<ClassSchedule> _myBookings = [];
  DateTime _selectedDate = DateTime.now();
  Map<String, bool> _bookingStatus = {};

  // Getters
  bool get isLoading => _isLoading;
  bool get isBooking => _isBooking;
  String? get error => _error;
  List<ClassSchedule> get schedules => _schedules;
  List<ClassSchedule> get myBookings => _myBookings;
  DateTime get selectedDate => _selectedDate;
  
  // Check if a class is already booked by the current user
  bool isClassBooked(String scheduleId) => _bookingStatus[scheduleId] ?? false;

  // Load schedules for the selected date
  Future<void> loadSchedules({
    required DateTime date,
    String? instructorId,
    String? room,
    String? difficultyLevel,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = startDate.add(const Duration(days: 1));

    final result = await getSchedules(
      startDate: startDate,
      endDate: endDate,
      instructorId: instructorId,
      room: room,
      difficultyLevel: difficultyLevel,
    );

    result.fold(
      (failure) {
        _error = _mapFailureToMessage(failure);
      },
      (schedules) {
        _schedules = schedules;
        _selectedDate = date;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // Load member's bookings
  Future<void> loadMyBookings(String memberId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final now = DateTime.now();
    final result = await getMemberBookings(
      memberId: memberId,
      startDate: now,
      upcomingOnly: true,
    );

    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (bookings) {
        _myBookings = bookings;
        // Update booking status for each schedule
        for (var schedule in _schedules) {
          _bookingStatus[schedule.id] = 
              _myBookings.any((b) => b.id == schedule.id);
        }
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // Book a class
  Future<bool> bookClass({
    required String scheduleId,
    required String memberId,
  }) async {
    _isBooking = true;
    _error = null;
    notifyListeners();

    final result = await bookClass(
      scheduleId: scheduleId,
      memberId: memberId,
    );

    bool success = false;
    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (_) {
        // Update local state
        final scheduleIndex = _schedules.indexWhere((s) => s.id == scheduleId);
        if (scheduleIndex != -1) {
          final schedule = _schedules[scheduleIndex];
          _schedules[scheduleIndex] = schedule.copyWith(
            currentBookings: schedule.currentBookings + 1,
          );
          _bookingStatus[scheduleId] = true;
          success = true;
        }
      },
    );

    _isBooking = false;
    notifyListeners();
    return success;
  }

  // Cancel a booking
  Future<bool> cancelBooking({
    required String scheduleId,
    required String memberId,
  }) async {
    _isBooking = true;
    _error = null;
    notifyListeners();

    final result = await cancelBooking(
      scheduleId: scheduleId,
      memberId: memberId,
    );

    bool success = false;
    result.fold(
      (failure) => _error = _mapFailureToMessage(failure),
      (_) {
        // Update local state
        final scheduleIndex = _schedules.indexWhere((s) => s.id == scheduleId);
        if (scheduleIndex != -1) {
          final schedule = _schedules[scheduleIndex];
          _schedules[scheduleIndex] = schedule.copyWith(
            currentBookings: schedule.currentBookings - 1,
          );
          _bookingStatus[scheduleId] = false;
          _myBookings.removeWhere((b) => b.id == scheduleId);
          success = true;
        }
      },
    );

    _isBooking = false;
    notifyListeners();
    return success;
  }

  // Toggle booking status
  Future<void> toggleBooking({
    required String scheduleId,
    required String memberId,
    required bool isCurrentlyBooked,
  }) async {
    if (isCurrentlyBooked) {
      await cancelBooking(scheduleId: scheduleId, memberId: memberId);
    } else {
      await bookClass(scheduleId: scheduleId, memberId: memberId);
    }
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
      return 'The requested resource was not found';
    } else if (failure is ConflictFailure) {
      return 'This time slot is already booked';
    } else if (failure is ValidationFailure) {
      return 'Invalid data: ${failure.message}';
    } else {
      return 'An unexpected error occurred';
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
