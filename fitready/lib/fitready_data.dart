import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ======================================
// FOOD MODEL
// ======================================

class Food {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const Food(this.name, this.calories, this.protein, this.carbs, this.fat);
}

// Approximate nutritional values per 100 grams.
const List<Food> foodCatalog = [
  Food('Chicken breast (cooked)', 165, 31, 0, 3.6),
  Food('White rice (cooked)', 130, 2.7, 28.2, 0.3),
  Food('Whole egg (cooked)', 155, 12.6, 1.1, 10.6),
  Food('Banana', 89, 1.1, 22.8, 0.3),
  Food('Oats (dry)', 389, 16.9, 66.3, 6.9),
  Food('Apple', 52, 0.3, 13.8, 0.2),
  Food('Potato (boiled)', 87, 1.9, 20.1, 0.1),
  Food('Plain whole-milk yogurt', 61, 3.5, 4.7, 3.3),
];

// ======================================
// FOOD ENTRY
// ======================================

class FoodEntry {
  final Food food;
  final double grams;

  const FoodEntry(this.food, this.grams);

  double get factor => grams / 100;

  double get calories => food.calories * factor;
  double get protein => food.protein * factor;
  double get carbs => food.carbs * factor;
  double get fat => food.fat * factor;
}

// ======================================
// SHARED APPLICATION DATA
// ======================================

class FitReadyData extends ChangeNotifier {
  static const String storageKey = 'fitready_saved_state';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> _lastSave = Future<void>.value();

  // ====================================
  // USER PROFILE
  // ====================================

  int? age;
  double? weight;
  double? height;

  String sex = 'Male';
  String activity = 'Moderately active';

  double? bmr;
  double? dailyCalories;

  final Map<String, double> activityFactors = {
    'Sedentary': 1.2,
    'Lightly active': 1.375,
    'Moderately active': 1.55,
    'Very active': 1.725,
  };

  // ====================================
  // DAILY MACRONUTRIENT TARGETS
  // ====================================

  double get proteinTarget => (dailyCalories ?? 0) * 0.25 / 4;

  double get carbsTarget => (dailyCalories ?? 0) * 0.45 / 4;

  double get fatTarget => (dailyCalories ?? 0) * 0.30 / 9;

  // ====================================
  // FOOD HISTORY
  // ====================================

  final List<FoodEntry> meals = [];

  double get totalCalories =>
      meals.fold<double>(0, (sum, item) => sum + item.calories);

  double get totalProtein =>
      meals.fold<double>(0, (sum, item) => sum + item.protein);

  double get totalCarbs =>
      meals.fold<double>(0, (sum, item) => sum + item.carbs);

  double get totalFat => meals.fold<double>(0, (sum, item) => sum + item.fat);

  // ====================================
  // WATER TRACKER
  // ====================================

  int waterMl = 0;
  double waterGoalLiters = 2.0;

  double get waterLiters => waterMl / 1000;

  // ====================================
  // UPDATE USER PROFILE
  // ====================================

  void updateProfile({
    required int newAge,
    required double newWeight,
    required double newHeight,
    required String newSex,
    required String newActivity,
  }) {
    age = newAge;
    weight = newWeight;
    height = newHeight;

    sex = newSex;
    activity = newActivity;

    // Mifflin-St Jeor formula
    bmr =
        (10 * newWeight) +
        (6.25 * newHeight) -
        (5 * newAge) +
        (newSex == 'Male' ? 5 : -161);

    dailyCalories = bmr! * activityFactors[newActivity]!;

    _changed();
  }

  // ====================================
  // ADD FOOD
  // ====================================

  void addFood(Food food, double grams) {
    if (!grams.isFinite || grams <= 0 || grams > 10000) {
      return;
    }

    meals.add(FoodEntry(food, grams));
    _changed();
  }

  // ====================================
  // REMOVE FOOD
  // ====================================

  void removeFood(int index) {
    if (index < 0 || index >= meals.length) {
      return;
    }

    meals.removeAt(index);
    _changed();
  }

  // ====================================
  // WATER FUNCTIONS
  // ====================================

  void addWater(int amount) {
    if (amount <= 0) return;

    waterMl += amount;
    _changed();
  }

  void removeWater() {
    waterMl = waterMl >= 250 ? waterMl - 250 : 0;
    _changed();
  }

  void changeWaterGoal(double difference) {
    waterGoalLiters = (waterGoalLiters + difference).clamp(0.5, 5.0).toDouble();

    _changed();
  }

  // ====================================
  // UPDATE PAGES AND SAVE DATA
  // ====================================

  void _changed() {
    // Update both pages.
    notifyListeners();

    // Create a snapshot of the current data.
    final savedData = jsonEncode({
      'age': age,
      'weight': weight,
      'height': height,
      'sex': sex,
      'activity': activity,
      'waterMl': waterMl,
      'waterGoalLiters': waterGoalLiters,
      'meals': meals.map((entry) {
        return {'name': entry.food.name, 'grams': entry.grams};
      }).toList(),
    });

    // Save changes in order.
    _lastSave = _lastSave
        .then((_) => _prefs.setString(storageKey, savedData))
        .catchError((Object error) {
          debugPrint('FitReady save error: $error');
        });
  }

  // ====================================
  // LOAD SAVED DATA
  // ====================================

  Future<void> loadState() async {
    try {
      final raw = await _prefs.getString(storageKey);

      if (raw == null) return;

      final saved = jsonDecode(raw);

      if (saved is! Map<String, dynamic>) return;

      // Restore profile.
      final savedAge = (saved['age'] as num?)?.toInt();
      final savedWeight = (saved['weight'] as num?)?.toDouble();
      final savedHeight = (saved['height'] as num?)?.toDouble();

      sex = saved['sex'] == 'Female' ? 'Female' : 'Male';

      final savedActivity = saved['activity'];

      activity =
          savedActivity is String && activityFactors.containsKey(savedActivity)
          ? savedActivity
          : 'Moderately active';

      if (savedAge != null &&
          savedWeight != null &&
          savedHeight != null &&
          savedAge >= 18 &&
          savedAge <= 100 &&
          savedWeight >= 25 &&
          savedWeight <= 350 &&
          savedHeight >= 100 &&
          savedHeight <= 250) {
        age = savedAge;
        weight = savedWeight;
        height = savedHeight;

        bmr =
            (10 * weight!) +
            (6.25 * height!) -
            (5 * age!) +
            (sex == 'Male' ? 5 : -161);

        dailyCalories = bmr! * activityFactors[activity]!;
      }

      // Restore water.
      final savedWater = saved['waterMl'];

      waterMl = savedWater is num && savedWater >= 0 ? savedWater.toInt() : 0;

      final savedGoal = saved['waterGoalLiters'];

      waterGoalLiters = savedGoal is num
          ? savedGoal.toDouble().clamp(0.5, 5.0).toDouble()
          : 2.0;

      // Restore meals.
      meals.clear();

      final savedMeals = saved['meals'];

      if (savedMeals is List) {
        for (final item in savedMeals) {
          if (item is! Map) continue;

          final name = item['name'];
          final grams = item['grams'];

          if (name is! String ||
              grams is! num ||
              !grams.toDouble().isFinite ||
              grams <= 0 ||
              grams > 10000) {
            continue;
          }

          for (final food in foodCatalog) {
            if (food.name == name) {
              meals.add(FoodEntry(food, grams.toDouble()));
              break;
            }
          }
        }
      }

      // Refresh the interface.
      notifyListeners();
    } catch (error) {
      debugPrint('FitReady load error: $error');
    }
  }
}
