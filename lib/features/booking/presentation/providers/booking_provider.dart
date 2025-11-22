import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/data/repositories/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepository _repository;
  
  // State
  List<GymClass> _upcomingClasses = [];
  List<GymClass> _myBookings = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();
  String? _selectedInstructor;
  String? _selectedDifficulty;
  String? _selectedRoom;

  // Getters
  List<GymClass> get upcomingClasses => _upcomingClasses;
  List<GymClass> get myBookings => _myBookings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;
  String? get selectedInstructor => _selectedInstructor;
  String? get selectedDifficulty => _selectedDifficulty;
  String? get selectedRoom => _selectedRoom;

  // Available filters
  List<String> get availableInstructors => _upcomingClasses
      .map((c) => c.instructor)
      .toSet()
      .toList()
    ..sort();

  List<String> get availableDifficulties => _upcomingClasses
      .map((c) => c.difficulty)
      .toSet()
      .toList()
    ..sort();

  List<String> get availableRooms => _upcomingClasses
      .map((c) => c.room)
      .toSet()
      .toList()
    ..sort();

  BookingProvider(this._repository);

  // Initialize provider
  Future<void> initialize() async {
    await Future.wait([
      loadUpcomingClasses(),
      loadMyBookings(),
    ]);
  }

  // Set selected date
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    loadUpcomingClasses();
    notifyListeners();
  }

  // Set filters
  void setFilters({
    String? instructor,
    String? difficulty,
    String? room,
  }) {
    _selectedInstructor = instructor;
    _selectedDifficulty = difficulty;
    _selectedRoom = room;
    loadUpcomingClasses();
  }

  // Clear all filters
  void clearFilters() {
    _selectedInstructor = null;
    _selectedDifficulty = null;
    _selectedRoom = null;
    loadUpcomingClasses();
  }

  // Load upcoming classes
  Future<void> loadUpcomingClasses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _upcomingClasses = await _repository.getUpcomingClasses(
        date: _selectedDate,
        instructor: _selectedInstructor,
        difficulty: _selectedDifficulty,
        room: _selectedRoom,
      );
    } catch (e) {
      _error = 'Failed to load classes. Please try again.';
      if (kDebugMode) {
        print('Error loading classes: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load user's bookings
  Future<void> loadMyBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myBookings = await _repository.getMyBookings();
    } catch (e) {
      _error = 'Failed to load your bookings. Please try again.';
      if (kDebugMode) {
        print('Error loading bookings: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Book a class
  Future<bool> bookClass(GymClass gymClass) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.bookClass(gymClass);
      if (result) {
        await loadUpcomingClasses();
        await loadMyBookings();
      }
      return result;
    } catch (e) {
      _error = 'Failed to book class. Please try again.';
      if (kDebugMode) {
        print('Error booking class: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cancel a booking
  Future<bool> cancelBooking(GymClass gymClass) async {
    if (gymClass.bookingId == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.cancelBooking(gymClass.bookingId!);
      if (result) {
        await loadUpcomingClasses();
        await loadMyBookings();
      }
      return result;
    } catch (e) {
      _error = 'Failed to cancel booking. Please try again.';
      if (kDebugMode) {
        print('Error canceling booking: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if a class is booked by the user
  bool isClassBooked(String classId) {
    return _myBookings.any((booking) => booking.id == classId);
  }

  // Get upcoming bookings (next 7 days)
  List<GymClass> getUpcomingBookings() {
    final now = DateTime.now();
    final weekFromNow = now.add(const Duration(days: 7));
    
    return _myBookings.where((booking) {
      return booking.startTime.isAfter(now) && 
             booking.startTime.isBefore(weekFromNow) &&
             !booking.isCancelled;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  // Get past bookings
  List<GymClass> getPastBookings() {
    final now = DateTime.now();
    
    return _myBookings.where((booking) {
      return booking.endTime.isBefore(now) || booking.isCancelled;
    }).toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }
}
