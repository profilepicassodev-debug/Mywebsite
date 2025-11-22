import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/diet_model.dart';
import '../services/api_service.dart';

class DietProvider extends ChangeNotifier {
  List<DietModel> _diets = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<DietModel> get diets => _diets;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fetch diet plans from API
  Future<void> fetchDietPlans() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiService = ApiService();
      final response = await apiService.get('/nutrition/diet-plans');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final dietsList = data is List ? data : (data['data'] ?? []);
        _diets = dietsList.map<DietModel>((json) => DietModel.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Failed to load diet plans: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Initialize with mock data (deprecated - use fetchDietPlans)
  @Deprecated('Use fetchDietPlans() instead')
  void initializeMockData() {
    _diets = [
      DietModel(
        id: 'd1',
        userId: '1',
        userName: 'John Doe',
        title: 'Weight Loss Diet Plan',
        description: 'High protein, low carb diet for weight loss',
        meals: [
          MealModel(
            id: 'm1',
            type: 'breakfast',
            name: 'Oatmeal with Berries',
            calories: 350,
            protein: 15,
            carbs: 45,
            fat: 8,
            time: '08:00',
          ),
          MealModel(
            id: 'm2',
            type: 'lunch',
            name: 'Grilled Chicken Salad',
            calories: 400,
            protein: 35,
            carbs: 20,
            fat: 15,
            time: '13:00',
          ),
          MealModel(
            id: 'm3',
            type: 'dinner',
            name: 'Salmon with Vegetables',
            calories: 450,
            protein: 40,
            carbs: 25,
            fat: 20,
            time: '19:00',
          ),
        ],
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      DietModel(
        id: 'd2',
        userId: '2',
        userName: 'Jane Smith',
        title: 'Muscle Building Diet',
        description: 'High protein diet for muscle growth',
        meals: [
          MealModel(
            id: 'm4',
            type: 'breakfast',
            name: 'Protein Pancakes',
            calories: 500,
            protein: 30,
            carbs: 40,
            fat: 15,
            time: '07:30',
          ),
          MealModel(
            id: 'm5',
            type: 'lunch',
            name: 'Chicken Rice Bowl',
            calories: 600,
            protein: 45,
            carbs: 60,
            fat: 12,
            time: '12:30',
          ),
        ],
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 45)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
    notifyListeners();
  }

  // Add diet
  void addDiet(DietModel diet) {
    _diets.add(diet);
    notifyListeners();
  }

  // Update diet
  void updateDiet(DietModel diet) {
    final index = _diets.indexWhere((d) => d.id == diet.id);
    if (index != -1) {
      _diets[index] = diet;
      notifyListeners();
    }
  }

  // Get diet by user
  DietModel? getDietByUser(String userId) {
    try {
      return _diets.firstWhere((d) => d.userId == userId && d.isActive);
    } catch (e) {
      return null;
    }
  }

  // Get active diets
  List<DietModel> getActiveDiets() {
    return _diets.where((d) => d.isActive).toList();
  }

  // Search diets
  List<DietModel> searchDiets(String query) {
    if (query.isEmpty) return _diets;
    
    return _diets.where((diet) {
      return diet.title.toLowerCase().contains(query.toLowerCase()) ||
             diet.description.toLowerCase().contains(query.toLowerCase()) ||
             diet.userName.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
