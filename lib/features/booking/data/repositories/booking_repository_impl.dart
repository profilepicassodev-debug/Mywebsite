import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:thexl_gym/core/constants/app_constants.dart';
import 'package:thexl_gym/core/error/exceptions.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final http.Client client;
  final String baseUrl;

  BookingRepositoryImpl({
    required this.client,
    this.baseUrl = AppConstants.apiUrl,
  });

  @override
  Future<List<GymClass>> getUpcomingClasses({
    required DateTime date,
    String? instructor,
    String? difficulty,
    String? room,
  }) async {
    try {
      // Format date to YYYY-MM-DD
      final formattedDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      
      // Build query parameters
      final params = {
        'date': formattedDate,
        if (instructor != null && instructor.isNotEmpty) 'instructor': instructor,
        if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
        if (room != null && room.isNotEmpty) 'room': room,
      };

      final uri = Uri.parse('$baseUrl/classes/upcoming').replace(
        queryParameters: params,
      );

      final response = await client.get(
        uri,
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => GymClass.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: 'Failed to load classes',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to fetch classes');
    }
  }

  @override
  Future<List<GymClass>> getMyBookings() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/bookings/my-bookings'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => GymClass.fromJson(json)).toList();
      } else {
        throw ServerException(
          message: 'Failed to load bookings',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to fetch your bookings');
    }
  }

  @override
  Future<bool> bookClass(GymClass gymClass) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/bookings/book'),
        headers: await _getHeaders(),
        body: json.encode({
          'classId': gymClass.id,
          'startTime': gymClass.startTime.toIso8601String(),
          'endTime': gymClass.endTime.toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        final errorData = json.decode(response.body);
        throw ServerException(
          message: errorData['message'] ?? 'Failed to book class',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to book class');
    }
  }

  @override
  Future<bool> cancelBooking(String bookingId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/bookings/$bookingId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw ServerException(
          message: 'Failed to cancel booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to cancel booking');
    }
  }

  @override
  Future<bool> isWaitlisted(String classId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/bookings/waitlist-status?classId=$classId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['isWaitlisted'] ?? false;
      } else {
        throw ServerException(
          message: 'Failed to check waitlist status',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to check waitlist status');
    }
  }

  @override
  Future<int> getWaitlistPosition(String classId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/bookings/waitlist-position?classId=$classId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['position'] ?? 0;
      } else {
        throw ServerException(
          message: 'Failed to get waitlist position',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      throw const ServerException(message: 'Failed to get waitlist position');
    }
  }

  // Helper method to get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    // TODO: Get token from secure storage
    final token = ''; // Get from secure storage
    
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}
