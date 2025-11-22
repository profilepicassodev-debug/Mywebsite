import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:equatable/equatable.dart';

class ClassSchedule extends Equatable {
  final String id;
  final String title;
  final String description;
  final String instructorId;
  final String instructorName;
  final String room;
  final DateTime startTime;
  final DateTime endTime;
  final int maxCapacity;
  final int currentBookings;
  final String difficultyLevel;
  final List<String> equipmentRequired;
  final bool isRecurring;
  final String? recurrencePattern; // daily, weekly, monthly
  final DateTime? recurrenceEndDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ClassSchedule({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorId,
    required this.instructorName,
    required this.room,
    required this.startTime,
    required this.endTime,
    this.maxCapacity = 20,
    this.currentBookings = 0,
    this.difficultyLevel = 'Intermediate',
    this.equipmentRequired = const [],
    this.isRecurring = false,
    this.recurrencePattern,
    this.recurrenceEndDate,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClassSchedule.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClassSchedule(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      instructorId: data['instructorId'] ?? '',
      instructorName: data['instructorName'] ?? '',
      room: data['room'] ?? 'Main Studio',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      maxCapacity: data['maxCapacity'] ?? 20,
      currentBookings: data['currentBookings'] ?? 0,
      difficultyLevel: data['difficultyLevel'] ?? 'Intermediate',
      equipmentRequired: List<String>.from(data['equipmentRequired'] ?? []),
      isRecurring: data['isRecurring'] ?? false,
      recurrencePattern: data['recurrencePattern'],
      recurrenceEndDate: data['recurrenceEndDate'] != null 
          ? (data['recurrenceEndDate'] as Timestamp).toDate() 
          : null,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'room': room,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'maxCapacity': maxCapacity,
      'currentBookings': currentBookings,
      'difficultyLevel': difficultyLevel,
      'equipmentRequired': equipmentRequired,
      'isRecurring': isRecurring,
      'recurrencePattern': recurrencePattern,
      'recurrenceEndDate': recurrenceEndDate != null 
          ? Timestamp.fromDate(recurrenceEndDate!) 
          : null,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ClassSchedule copyWith({
    String? id,
    String? title,
    String? description,
    String? instructorId,
    String? instructorName,
    String? room,
    DateTime? startTime,
    DateTime? endTime,
    int? maxCapacity,
    int? currentBookings,
    String? difficultyLevel,
    List<String>? equipmentRequired,
    bool? isRecurring,
    String? recurrencePattern,
    DateTime? recurrenceEndDate,
    bool? isActive,
  }) {
    return ClassSchedule(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      instructorId: instructorId ?? this.instructorId,
      instructorName: instructorName ?? this.instructorName,
      room: room ?? this.room,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      currentBookings: currentBookings ?? this.currentBookings,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      equipmentRequired: equipmentRequired ?? this.equipmentRequired,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrencePattern: recurrencePattern ?? this.recurrencePattern,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  bool get isFull => currentBookings >= maxCapacity;
  bool get isUpcoming => startTime.isAfter(DateTime.now());
  Duration get duration => endTime.difference(startTime);
  String get timeRange => '${_formatTime(startTime)} - ${_formatTime(endTime)}';

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        title,
        instructorId,
        startTime,
        endTime,
        isActive,
      ];
}
