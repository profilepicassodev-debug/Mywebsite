import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/media_models.dart';

class MediaController extends GetxController {
  static MediaController get to => Get.find();

  final RxList<VideoModel> _videos = <VideoModel>[].obs;
  final RxList<SessionModel> _sessions = <SessionModel>[].obs;
  final RxList<MediaGalleryItem> _galleryItems = <MediaGalleryItem>[].obs;
  final RxBool _isLoading = false.obs;

  List<VideoModel> get videos => _videos;
  List<SessionModel> get sessions => _sessions;
  List<MediaGalleryItem> get galleryItems => _galleryItems;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    _initializeMockData();
  }

  void _initializeMockData() {
    _isLoading.value = true;
    
    // Mock Videos
    _videos.value = [
      VideoModel(
        id: '1',
        title: 'Morning Yoga Flow',
        description: 'Start your day with this energizing yoga session',
        thumbnailUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=400',
        videoUrl: 'https://example.com/video1.mp4',
        duration: const Duration(minutes: 30),
        category: 'Yoga',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        isLive: true,
        viewCount: 1250,
        instructorName: 'Sarah Johnson',
        instructorImageUrl: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
      ),
      VideoModel(
        id: '2',
        title: 'HIIT Cardio Blast',
        description: 'High-intensity interval training for maximum results',
        thumbnailUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        videoUrl: 'https://example.com/video2.mp4',
        duration: const Duration(minutes: 25),
        category: 'Cardio',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        isLive: false,
        viewCount: 890,
        instructorName: 'Mike Chen',
        instructorImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100',
      ),
      VideoModel(
        id: '3',
        title: 'Strength Training Basics',
        description: 'Learn proper form and technique for strength training',
        thumbnailUrl: 'https://images.unsplash.com/photo-1534258936925-c58bed479fcb?w=400',
        videoUrl: 'https://example.com/video3.mp4',
        duration: const Duration(minutes: 45),
        category: 'Strength',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isLive: false,
        viewCount: 2100,
        instructorName: 'Alex Rodriguez',
        instructorImageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100',
      ),
    ];

    // Mock Sessions
    _sessions.value = [
      SessionModel(
        id: '1',
        title: 'Personal Training Session',
        description: 'One-on-one training with your personal trainer',
        scheduledTime: DateTime.now().add(const Duration(hours: 2)),
        duration: const Duration(minutes: 60),
        instructorName: 'John Trainer',
        instructorImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100',
        status: 'upcoming',
        type: 'workout',
        meetingLink: 'https://meet.google.com/abc-defg-hij',
        participants: ['member_001'],
      ),
      SessionModel(
        id: '2',
        title: 'Nutrition Consultation',
        description: 'Weekly nutrition check-in and meal planning',
        scheduledTime: DateTime.now().subtract(const Duration(hours: 1)),
        duration: const Duration(minutes: 30),
        instructorName: 'Dr. Sarah Nutritionist',
        instructorImageUrl: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
        status: 'completed',
        type: 'nutrition',
        participants: ['member_001'],
      ),
      SessionModel(
        id: '3',
        title: 'Group Fitness Class',
        description: 'High-energy group workout session',
        scheduledTime: DateTime.now().add(const Duration(days: 1)),
        duration: const Duration(minutes: 45),
        instructorName: 'Lisa Fitness',
        instructorImageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
        status: 'upcoming',
        type: 'workout',
        participants: ['member_001', 'member_002', 'member_003'],
      ),
    ];

    // Mock Gallery Items
    _galleryItems.value = [
      MediaGalleryItem(
        id: '1',
        title: 'Gym Anniversary Event',
        description: 'Celebrating 5 years of fitness excellence',
        imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        type: 'event',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        tags: ['anniversary', 'celebration', 'community'],
        instructorName: 'Event Team',
      ),
      MediaGalleryItem(
        id: '2',
        title: 'New Equipment Setup',
        description: 'Latest fitness equipment installation',
        imageUrl: 'https://images.unsplash.com/photo-1534258936925-c58bed479fcb?w=400',
        type: 'workout',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        tags: ['equipment', 'upgrade', 'facility'],
        instructorName: 'Maintenance Team',
      ),
      MediaGalleryItem(
        id: '3',
        title: 'Member Achievement',
        description: 'Congratulations to our member of the month!',
        imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=400',
        type: 'achievement',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        tags: ['achievement', 'recognition', 'success'],
        instructorName: 'Management',
      ),
      MediaGalleryItem(
        id: '4',
        title: 'Yoga Workshop',
        description: 'Special yoga workshop with guest instructor',
        imageUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=400',
        type: 'workout',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        videoUrl: 'https://example.com/yoga-workshop.mp4',
        tags: ['yoga', 'workshop', 'flexibility'],
        instructorName: 'Master Yogi',
      ),
      MediaGalleryItem(
        id: '5',
        title: 'HIIT Workout Video',
        description: 'High-intensity interval training session',
        imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        type: 'workout',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        videoUrl: 'https://example.com/hiit-workout.mp4',
        tags: ['hiit', 'cardio', 'intensity'],
        instructorName: 'Coach Alex',
      ),
      MediaGalleryItem(
        id: '6',
        title: 'Nutrition Seminar',
        description: 'Healthy eating habits and meal planning',
        imageUrl: 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=400',
        type: 'event',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        videoUrl: 'https://example.com/nutrition-seminar.mp4',
        tags: ['nutrition', 'seminar', 'health'],
        instructorName: 'Dr. Sarah Nutritionist',
      ),
    ];

    _isLoading.value = false;
  }

  List<VideoModel> get liveVideos => _videos.where((video) => video.isLive).toList();
  List<VideoModel> get recentVideos => _videos.take(3).toList();
  List<SessionModel> get upcomingSessions => _sessions.where((session) => session.status == 'upcoming').toList();
  List<SessionModel> get recentSessions => _sessions.where((session) => session.status == 'completed').take(3).toList();
  List<MediaGalleryItem> get recentGalleryItems => _galleryItems.take(6).toList();

  void joinSession(String sessionId) {
    final session = _sessions.firstWhereOrNull((s) => s.id == sessionId);
    if (session != null && session.meetingLink != null) {
      // In a real app, you would launch the meeting link
      Get.snackbar(
        'Joining Session',
        'Opening ${session.title}...',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  void playVideo(String videoId) {
    final video = _videos.firstWhereOrNull((v) => v.id == videoId);
    if (video != null) {
      // In a real app, you would launch the video player
      Get.snackbar(
        'Playing Video',
        'Starting ${video.title}...',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
    }
  }
}
