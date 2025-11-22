import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../services/api_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _currentUser;
  List<UserModel> _members = [];
  List<UserModel> _trainers = [];
  List<UserModel> _nutritionists = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  UserModel? get currentUser => _currentUser;
  List<UserModel> get members => _members;
  List<UserModel> get trainers => _trainers;
  List<UserModel> get nutritionists => _nutritionists;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fetch user data from API
  Future<void> fetchUserData() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiService = ApiService();
      final response = await apiService.get('/users/me');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentUser = UserModel.fromJson(data);
      }
    } catch (e) {
      _errorMessage = 'Failed to load user data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Initialize with mock data (deprecated - use fetchUserData)
  @Deprecated('Use fetchUserData() instead')
  void initializeMockData() {
    _currentUser = UserModel(
      id: '1',
      name: 'John Doe',
      email: 'john.doe@thexlgym.com',
      phone: '+91 9876543210',
      role: UserRole.member,
      membershipType: 'premium',
      joinDate: DateTime.now().subtract(const Duration(days: 30)),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      profileImageUrl: 'https://via.placeholder.com/150',
      isActive: true,
    );

    _members = [
      UserModel(
        id: '1',
        name: 'John Doe',
        email: 'john.doe@thexlgym.com',
        phone: '+91 9876543210',
        role: UserRole.member,
        membershipType: 'premium',
        joinDate: DateTime.now().subtract(const Duration(days: 30)),
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
      UserModel(
        id: '2',
        name: 'Jane Smith',
        email: 'jane.smith@thexlgym.com',
        phone: '+91 9876543211',
        role: UserRole.member,
        membershipType: 'basic',
        joinDate: DateTime.now().subtract(const Duration(days: 15)),
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
      UserModel(
        id: '3',
        name: 'Mike Johnson',
        email: 'mike.johnson@thexlgym.com',
        phone: '+91 9876543212',
        role: UserRole.member,
        membershipType: 'vip',
        joinDate: DateTime.now().subtract(const Duration(days: 60)),
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
    ];

    _trainers = [
      UserModel(
        id: 't1',
        name: 'Alex Trainer',
        email: 'alex.trainer@thexlgym.com',
        phone: '+91 9876543213',
        role: UserRole.trainer,
        membershipType: '',
        joinDate: DateTime.now().subtract(const Duration(days: 365)),
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
      UserModel(
        id: 't2',
        name: 'Sarah Coach',
        email: 'sarah.coach@thexlgym.com',
        phone: '+91 9876543214',
        role: UserRole.trainer,
        membershipType: '',
        joinDate: DateTime.now().subtract(const Duration(days: 200)),
        createdAt: DateTime.now().subtract(const Duration(days: 200)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
    ];

    _nutritionists = [
      UserModel(
        id: 'n1',
        name: 'Dr. Emily Nutrition',
        email: 'emily.nutrition@thexlgym.com',
        phone: '+91 9876543215',
        role: UserRole.nutritionist,
        membershipType: '',
        joinDate: DateTime.now().subtract(const Duration(days: 300)),
        createdAt: DateTime.now().subtract(const Duration(days: 300)),
        profileImageUrl: 'https://via.placeholder.com/150',
        isActive: true,
      ),
    ];

    notifyListeners();
  }

  // Update current user
  void updateCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  // Add member
  void addMember(UserModel member) {
    _members.add(member);
    notifyListeners();
  }

  // Update member
  void updateMember(UserModel member) {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index != -1) {
      _members[index] = member;
      notifyListeners();
    }
  }

  // Remove member
  void removeMember(String memberId) {
    _members.removeWhere((m) => m.id == memberId);
    notifyListeners();
  }

  // Get member by ID
  UserModel? getMemberById(String id) {
    try {
      return _members.firstWhere((member) => member.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get trainer by ID
  UserModel? getTrainerById(String id) {
    try {
      return _trainers.firstWhere((trainer) => trainer.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get nutritionist by ID
  UserModel? getNutritionistById(String id) {
    try {
      return _nutritionists.firstWhere((nutritionist) => nutritionist.id == id);
    } catch (e) {
      return null;
    }
  }

  // Search members
  List<UserModel> searchMembers(String query) {
    if (query.isEmpty) return _members;
    
    return _members.where((member) {
      return member.name.toLowerCase().contains(query.toLowerCase()) ||
             member.email.toLowerCase().contains(query.toLowerCase()) ||
             member.phone.contains(query);
    }).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
