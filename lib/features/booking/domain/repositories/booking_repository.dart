import 'package:thexl_gym/features/booking/data/models/class_model.dart';

abstract class BookingRepository {
  /// Fetches a list of upcoming classes with optional filters
  /// 
  /// [date] - The date to fetch classes for
  /// [instructor] - Filter by instructor name
  /// [difficulty] - Filter by difficulty level
  /// [room] - Filter by room name
  Future<List<GymClass>> getUpcomingClasses({
    required DateTime date,
    String? instructor,
    String? difficulty,
    String? room,
  });

  /// Fetches the current user's bookings
  Future<List<GymClass>> getMyBookings();

  /// Books a class for the current user
  /// 
  /// Returns `true` if booking was successful, `false` otherwise
  Future<bool> bookClass(GymClass gymClass);

  /// Cancels a booking
  /// 
  /// [bookingId] - The ID of the booking to cancel
  /// Returns `true` if cancellation was successful, `false` otherwise
  Future<bool> cancelBooking(String bookingId);

  /// Checks if the current user is waitlisted for a class
  /// 
  /// [classId] - The ID of the class to check
  Future<bool> isWaitlisted(String classId);

  /// Gets the waitlist position for a class
  /// 
  /// [classId] - The ID of the class to check
  /// Returns the position in the waitlist (0 if not waitlisted)
  Future<int> getWaitlistPosition(String classId);
}
