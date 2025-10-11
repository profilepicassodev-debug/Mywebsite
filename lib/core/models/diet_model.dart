class DietModel {
  final String id;
  final String userId;
  final String userName;
  final String title;
  final String description;
  final List<MealModel> meals;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final DateTime createdAt;
  final String? nutritionistId;
  final String? nutritionistName;
  final Map<String, dynamic>? goals;
  final Map<String, dynamic>? restrictions;

  DietModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.title,
    required this.description,
    required this.meals,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.createdAt,
    this.nutritionistId,
    this.nutritionistName,
    this.goals,
    this.restrictions,
  });

  factory DietModel.fromJson(Map<String, dynamic> json) {
    return DietModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      meals: (json['meals'] as List<dynamic>?)
          ?.map((meal) => MealModel.fromJson(meal))
          .toList() ?? [],
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['endDate'] ?? DateTime.now().toIso8601String()),
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      nutritionistId: json['nutritionistId'],
      nutritionistName: json['nutritionistName'],
      goals: json['goals'],
      restrictions: json['restrictions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'title': title,
      'description': description,
      'meals': meals.map((meal) => meal.toJson()).toList(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'nutritionistId': nutritionistId,
      'nutritionistName': nutritionistName,
      'goals': goals,
      'restrictions': restrictions,
    };
  }

  DietModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? title,
    String? description,
    List<MealModel>? meals,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
    String? nutritionistId,
    String? nutritionistName,
    Map<String, dynamic>? goals,
    Map<String, dynamic>? restrictions,
  }) {
    return DietModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      title: title ?? this.title,
      description: description ?? this.description,
      meals: meals ?? this.meals,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      nutritionistId: nutritionistId ?? this.nutritionistId,
      nutritionistName: nutritionistName ?? this.nutritionistName,
      goals: goals ?? this.goals,
      restrictions: restrictions ?? this.restrictions,
    );
  }

  // Calculate total calories for the day
  double get totalCalories {
    return meals.fold(0.0, (sum, meal) => sum + meal.calories);
  }

  // Calculate total protein for the day
  double get totalProtein {
    return meals.fold(0.0, (sum, meal) => sum + meal.protein);
  }

  // Calculate total carbs for the day
  double get totalCarbs {
    return meals.fold(0.0, (sum, meal) => sum + meal.carbs);
  }

  // Calculate total fat for the day
  double get totalFat {
    return meals.fold(0.0, (sum, meal) => sum + meal.fat);
  }

  @override
  String toString() {
    return 'DietModel(id: $id, title: $title, userName: $userName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DietModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class MealModel {
  final String id;
  final String type; // breakfast, lunch, dinner, snack
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String time;
  final String? description;
  final List<String>? ingredients;
  final String? instructions;

  MealModel({
    required this.id,
    required this.type,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.time,
    this.description,
    this.ingredients,
    this.instructions,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      calories: (json['calories'] ?? 0).toDouble(),
      protein: (json['protein'] ?? 0).toDouble(),
      carbs: (json['carbs'] ?? 0).toDouble(),
      fat: (json['fat'] ?? 0).toDouble(),
      time: json['time'] ?? '',
      description: json['description'],
      ingredients: (json['ingredients'] as List<dynamic>?)?.cast<String>(),
      instructions: json['instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'time': time,
      'description': description,
      'ingredients': ingredients,
      'instructions': instructions,
    };
  }

  MealModel copyWith({
    String? id,
    String? type,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? time,
    String? description,
    List<String>? ingredients,
    String? instructions,
  }) {
    return MealModel(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      time: time ?? this.time,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  String toString() {
    return 'MealModel(id: $id, name: $name, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MealModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
