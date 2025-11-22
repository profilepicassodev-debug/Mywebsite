import 'package:dartz/dartz.dart';
import 'package:thexl_gym/core/error/failures.dart';
import 'package:thexl_gym/features/schedule/data/models/class_schedule_model.dart';

abstract class ScheduleRepository {
  // Get all schedules within a date range
  Future<Either<Failure, List<ClassSchedule>>> getSchedules({
    required DateTime startDate,
    required DateTime endDate,
    String? instructorId,
    String? room,
    String? difficultyLevel,
  });

  // Get a single schedule by ID
  Future<Either<Failure, ClassSchedule>> getSchedule(String scheduleId);

  // Create a new schedule
  Future<Either<Failure, ClassSchedule>> createSchedule(ClassSchedule schedule);

  // Update an existing schedule
  Future<Either<Failure, void>> updateSchedule(ClassSchedule schedule);

  // Delete a schedule
  Future<Either<Failure, void>> deleteSchedule(String scheduleId);

  // Book a class for a member
  Future<Either<Failure, void>> bookClass({
    required String scheduleId,
    required String memberId,
  });

  // Cancel a class booking
  Future<Either<Failure, void>> cancelBooking({
    required String scheduleId,
    required String memberId,
  });

  // Get member's booked classes
  Future<Either<Failure, List<ClassSchedule>>> getMemberBookings({
    required String memberId,
    DateTime? startDate,
    DateTime? endDate,
    bool upcomingOnly = true,
  });

  // Get instructor's schedule
  Future<Either<Failure, List<ClassSchedule>>> getInstructorSchedule({
    required String instructorId,
    required DateTime startDate,
    required DateTime endDate,
  });

  // Check member's booking status for a class
  Future<Either<Failure, bool>> isMemberBooked({
    required String scheduleId,
    required String memberId,
  });

  // Get class participants
  Future<Either<Failure, List<Map<String, dynamic>>>> getClassParticipants({
    required String scheduleId,
  });
}
