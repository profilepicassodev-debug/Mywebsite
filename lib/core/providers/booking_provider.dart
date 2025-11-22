import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/booking_model.dart';
import '../services/api_service.dart';

class BookingProvider extends ChangeNotifier {
  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fetch bookings from API
  Future<void> fetchBookings() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiService = ApiService();
      final response = await apiService.get('/bookings');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bookingsList = data is List ? data : (data['data'] ?? []);
        _bookings = bookingsList.map<BookingModel>((json) => BookingModel.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Failed to load bookings: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Initialize with mock data (deprecated - use fetchBookings)
  @Deprecated('Use fetchBookings() instead')
  void initializeMockData() {
    _bookings = [
      BookingModel(
        id: 'b1',
        userId: '1',
        userName: 'John Doe',
        type: 'massage',
        date: DateTime.now().add(const Duration(days: 1)),
        time: '10:00',
        duration: 60,
        status: 'confirmed',
        notes: 'Deep tissue massage',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      BookingModel(
        id: 'b2',
        userId: '2',
        userName: 'Jane Smith',
        type: 'swimming',
        date: DateTime.now().add(const Duration(days: 2)),
        time: '14:00',
        duration: 45,
        status: 'pending',
        notes: 'Lane 3',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      BookingModel(
        id: 'b3',
        userId: '3',
        userName: 'Mike Johnson',
        type: 'training',
        date: DateTime.now().add(const Duration(days: 3)),
        time: '16:00',
        duration: 90,
        status: 'confirmed',
        notes: 'Personal training session',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];
    notifyListeners();
  }

  // Add booking
  void addBooking(BookingModel booking) {
    _bookings.add(booking);
    notifyListeners();
  }

  // Update booking
  void updateBooking(BookingModel booking) {
    final index = _bookings.indexWhere((b) => b.id == booking.id);
    if (index != -1) {
      _bookings[index] = booking;
      notifyListeners();
    }
  }

  // Cancel booking
  void cancelBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(status: 'cancelled');
      notifyListeners();
    }
  }

  // Get bookings by user
  List<BookingModel> getBookingsByUser(String userId) {
    return _bookings.where((b) => b.userId == userId).toList();
  }

  // Get bookings by type
  List<BookingModel> getBookingsByType(String type) {
    return _bookings.where((b) => b.type == type).toList();
  }

  // Get bookings by date
  List<BookingModel> getBookingsByDate(DateTime date) {
    return _bookings.where((b) => 
      b.date.year == date.year &&
      b.date.month == date.month &&
      b.date.day == date.day
    ).toList();
  }

  // Search bookings
  List<BookingModel> searchBookings(String query) {
    if (query.isEmpty) return _bookings;
    
    return _bookings.where((booking) {
      return booking.userName.toLowerCase().contains(query.toLowerCase()) ||
             booking.type.toLowerCase().contains(query.toLowerCase()) ||
             (booking.notes?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
