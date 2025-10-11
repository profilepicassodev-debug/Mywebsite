class VideoModel {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final Duration duration;
  final String category;
  final DateTime createdAt;
  final bool isLive;
  final int viewCount;
  final String instructorName;
  final String instructorImageUrl;

  const VideoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.duration,
    required this.category,
    required this.createdAt,
    this.isLive = false,
    this.viewCount = 0,
    required this.instructorName,
    required this.instructorImageUrl,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      videoUrl: json['videoUrl'] ?? '',
      duration: Duration(minutes: json['duration'] ?? 0),
      category: json['category'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      isLive: json['isLive'] ?? false,
      viewCount: json['viewCount'] ?? 0,
      instructorName: json['instructorName'] ?? '',
      instructorImageUrl: json['instructorImageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'videoUrl': videoUrl,
      'duration': duration.inMinutes,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'isLive': isLive,
      'viewCount': viewCount,
      'instructorName': instructorName,
      'instructorImageUrl': instructorImageUrl,
    };
  }
}

class SessionModel {
  final String id;
  final String title;
  final String description;
  final DateTime scheduledTime;
  final Duration duration;
  final String instructorName;
  final String instructorImageUrl;
  final String status; // upcoming, live, completed
  final String type; // workout, nutrition, consultation
  final String? meetingLink;
  final List<String> participants;

  const SessionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.duration,
    required this.instructorName,
    required this.instructorImageUrl,
    required this.status,
    required this.type,
    this.meetingLink,
    this.participants = const [],
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      scheduledTime: DateTime.parse(json['scheduledTime'] ?? DateTime.now().toIso8601String()),
      duration: Duration(minutes: json['duration'] ?? 0),
      instructorName: json['instructorName'] ?? '',
      instructorImageUrl: json['instructorImageUrl'] ?? '',
      status: json['status'] ?? 'upcoming',
      type: json['type'] ?? 'workout',
      meetingLink: json['meetingLink'],
      participants: List<String>.from(json['participants'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledTime': scheduledTime.toIso8601String(),
      'duration': duration.inMinutes,
      'instructorName': instructorName,
      'instructorImageUrl': instructorImageUrl,
      'status': status,
      'type': type,
      'meetingLink': meetingLink,
      'participants': participants,
    };
  }
}

class MediaGalleryItem {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String type; // workout, event, achievement
  final DateTime createdAt;
  final String? videoUrl;
  final List<String> tags;
  final String? instructorName;

  const MediaGalleryItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.type,
    required this.createdAt,
    this.videoUrl,
    this.tags = const [],
    this.instructorName,
  });

  factory MediaGalleryItem.fromJson(Map<String, dynamic> json) {
    return MediaGalleryItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      type: json['type'] ?? 'workout',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      videoUrl: json['videoUrl'],
      tags: List<String>.from(json['tags'] ?? []),
      instructorName: json['instructorName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'videoUrl': videoUrl,
      'tags': tags,
      'instructorName': instructorName,
    };
  }
}
