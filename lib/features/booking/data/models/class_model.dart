class GymClass {
  final String id;
  final String name;
  final String description;
  final String instructor;
  final String instructorId;
  final String imageUrl;
  final int duration; // in minutes
  final int capacity;
  final int bookedCount;
  final String difficulty; // Beginner, Intermediate, Advanced
  final List<String> tags;
  final DateTime startTime;
  final DateTime endTime;
  final String room;
  final bool isRecurring;
  final bool isCancelled;
  final bool isFull;
  final bool isBooked;
  final DateTime? bookingDate;
  final String? bookingId;

  GymClass({
    required this.id,
    required this.name,
    this.description = '',
    required this.instructor,
    required this.instructorId,
    this.imageUrl = 'assets/images/class_placeholder.jpg',
    required this.duration,
    required this.capacity,
    this.bookedCount = 0,
    this.difficulty = 'Intermediate',
    this.tags = const [],
    required this.startTime,
    required this.endTime,
    required this.room,
    this.isRecurring = false,
    this.isCancelled = false,
    this.isBooked = false,
    this.bookingDate,
    this.bookingId,
  });

  bool get isAvailable => !isCancelled && !isFull;
  bool get isUpcoming => startTime.isAfter(DateTime.now());
  int get availableSpots => capacity - bookedCount;
  double get bookingPercentage => capacity > 0 ? bookedCount / capacity : 0;

  factory GymClass.fromJson(Map<String, dynamic> json) {
    return GymClass(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unnamed Class',
      description: json['description'] ?? '',
      instructor: json['instructor'] ?? 'Unknown Instructor',
      instructorId: json['instructorId'] ?? '',
      imageUrl: json['imageUrl'] ?? 'assets/images/class_placeholder.jpg',
      duration: json['duration'] ?? 60,
      capacity: json['capacity'] ?? 20,
      bookedCount: json['bookedCount'] ?? 0,
      difficulty: json['difficulty'] ?? 'Intermediate',
      tags: List<String>.from(json['tags'] ?? []),
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      room: json['room'] ?? 'Main Studio',
      isRecurring: json['isRecurring'] ?? false,
      isCancelled: json['isCancelled'] ?? false,
      isBooked: json['isBooked'] ?? false,
      bookingDate: json['bookingDate'] != null ? DateTime.parse(json['bookingDate']) : null,
      bookingId: json['bookingId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'instructor': instructor,
      'instructorId': instructorId,
      'imageUrl': imageUrl,
      'duration': duration,
      'capacity': capacity,
      'bookedCount': bookedCount,
      'difficulty': difficulty,
      'tags': tags,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'room': room,
      'isRecurring': isRecurring,
      'isCancelled': isCancelled,
      'isBooked': isBooked,
      'bookingDate': bookingDate?.toIso8601String(),
      'bookingId': bookingId,
    };
  }

  GymClass copyWith({
    String? id,
    String? name,
    String? description,
    String? instructor,
    String? instructorId,
    String? imageUrl,
    int? duration,
    int? capacity,
    int? bookedCount,
    String? difficulty,
    List<String>? tags,
    DateTime? startTime,
    DateTime? endTime,
    String? room,
    bool? isRecurring,
    bool? isCancelled,
    bool? isBooked,
    DateTime? bookingDate,
    String? bookingId,
  }) {
    return GymClass(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      instructor: instructor ?? this.instructor,
      instructorId: instructorId ?? this.instructorId,
      imageUrl: imageUrl ?? this.imageUrl,
      duration: duration ?? this.duration,
      capacity: capacity ?? this.capacity,
      bookedCount: bookedCount ?? this.bookedCount,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? List.from(this.tags),
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      isRecurring: isRecurring ?? this.isRecurring,
      isCancelled: isCancelled ?? this.isCancelled,
      isBooked: isBooked ?? this.isBooked,
      bookingDate: bookingDate ?? this.bookingDate,
      bookingId: bookingId ?? this.bookingId,
    );
  }
}
