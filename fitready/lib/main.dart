import 'package:flutter/material.dart';

void main() {
  runApp(const FitReadyApp());
}

// APP COLORS
const Color green = Color(0xFF69E69A);
const Color background = Color(0xFF101417);
const Color cardBackground = Color(0xFF1C252B);
const Color inputBackground = Color(0xFF263038);
const Color blue = Color(0xFF38BDF8);

// ==========================================
// FOOD DATA
// Values are approximate per 100 grams.
// ==========================================

class Food {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const Food(this.name, this.calories, this.protein, this.carbs, this.fat);
}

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

// FOOD ENTRY
class FoodEntry {
  final Food food;
  final double grams;

  FoodEntry(this.food, this.grams);

  double get factor => grams / 100;

  double get calories => food.calories * factor;
  double get protein => food.protein * factor;
  double get carbs => food.carbs * factor;
  double get fat => food.fat * factor;
}

// ==========================================
// MAIN APPLICATION
// ==========================================

class FitReadyApp extends StatelessWidget {
  const FitReadyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitReady',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const FitReadyHome(),
    );
  }
}

class FitReadyHome extends StatefulWidget {
  const FitReadyHome({super.key});

  @override
  State<FitReadyHome> createState() => _FitReadyHomeState();
}

class _FitReadyHomeState extends State<FitReadyHome> {
  // ========================================
  // BODY PROFILE
  // ========================================

  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();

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

  // ========================================
  // DAILY MACRONUTRIENT TARGETS
  // Protein 25%, Carbs 45%, Fat 30%
  // ========================================

  double get dailyProteinTarget => (dailyCalories ?? 0) * 0.25 / 4;

  double get dailyCarbsTarget => (dailyCalories ?? 0) * 0.45 / 4;

  double get dailyFatTarget => (dailyCalories ?? 0) * 0.30 / 9;

  // ========================================
  // FOOD TRACKER
  // ========================================

  Food selectedFood = foodCatalog.first;

  final gramsController = TextEditingController(text: '100');

  final List<FoodEntry> meals = [];

  double get totalCalories =>
      meals.fold(0.0, (sum, item) => sum + item.calories);

  double get totalProtein => meals.fold(0.0, (sum, item) => sum + item.protein);

  double get totalCarbs => meals.fold(0.0, (sum, item) => sum + item.carbs);

  double get totalFat => meals.fold(0.0, (sum, item) => sum + item.fat);

  // ========================================
  // WATER TRACKER
  // ========================================

  int waterMl = 0;
  double waterGoalLiters = 2.0;

  double get waterLiters => waterMl / 1000;

  void addWater(int ml) {
    setState(() {
      waterMl += ml;
    });
  }

  void removeWater() {
    setState(() {
      waterMl = waterMl >= 250 ? waterMl - 250 : 0;
    });
  }

  void changeWaterGoal(double change) {
    setState(() {
      waterGoalLiters = (waterGoalLiters + change).clamp(0.5, 5.0).toDouble();
    });
  }

  // ========================================
  // CALCULATE DAILY CALORIES
  // ========================================

  void calculateCalories() {
    final age = int.tryParse(ageController.text.trim());
    final weight = double.tryParse(weightController.text.trim());
    final height = double.tryParse(heightController.text.trim());

    if (age == null ||
        weight == null ||
        height == null ||
        !weight.isFinite ||
        !height.isFinite ||
        age < 18 ||
        age > 100 ||
        weight < 25 ||
        weight > 350 ||
        height < 100 ||
        height > 250) {
      showMessage('Enter a valid adult age, weight, and height.');
      return;
    }

    FocusScope.of(context).unfocus();

    // Mifflin-St Jeor equation
    final calculatedBmr =
        10 * weight + 6.25 * height - 5 * age + (sex == 'Male' ? 5 : -161);

    setState(() {
      bmr = calculatedBmr;
      dailyCalories = calculatedBmr * activityFactors[activity]!;
    });
  }

  // ========================================
  // ADD / REMOVE FOOD
  // ========================================

  void addSelectedFood() {
    final grams = double.tryParse(gramsController.text.trim());

    if (grams == null || !grams.isFinite || grams <= 0 || grams > 10000) {
      showMessage('Enter a valid food quantity in grams.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      meals.add(FoodEntry(selectedFood, grams));
    });
  }

  void removeFood(int index) {
    setState(() {
      meals.removeAt(index);
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ========================================
  // REUSABLE UI COMPONENTS
  // ========================================

  Widget section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: green,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget numberField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget statBox(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 15),
        decoration: BoxDecoration(
          color: inputBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: green,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget progressBar(double current, double target, {Color color = green}) {
    final progress = target > 0
        ? (current / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 12,
        backgroundColor: const Color(0xFF34424A),
        valueColor: AlwaysStoppedAnimation<Color>(
          current > target ? Colors.orangeAccent : color,
        ),
      ),
    );
  }

  Widget progressRow(
    String label,
    double current,
    double target,
    String unit, {
    Color color = green,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                '${current.toStringAsFixed(1)} / '
                '${target.toStringAsFixed(1)} $unit',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 9),
          progressBar(current, target, color: color),
        ],
      ),
    );
  }

  // ========================================
  // WATER CONTROLS INSIDE FITNESS RESULTS
  // ========================================

  Widget buildWaterTracker() {
    return Column(
      children: [
        const Divider(height: 40),

        const Row(
          children: [
            Icon(Icons.water_drop, color: blue),
            SizedBox(width: 8),
            Text(
              'Daily Water Tracker',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            statBox('Water Consumed', '${waterLiters.toStringAsFixed(2)} L'),
            const SizedBox(width: 8),
            statBox('Water Goal', '${waterGoalLiters.toStringAsFixed(2)} L'),
          ],
        ),

        const SizedBox(height: 20),

        progressBar(waterLiters, waterGoalLiters, color: blue),

        const SizedBox(height: 12),

        Text(
          waterLiters >= waterGoalLiters
              ? 'Your selected water goal is reached!'
              : '${(waterGoalLiters - waterLiters).toStringAsFixed(2)} L remaining',
          style: const TextStyle(color: Colors.white70),
        ),

        const SizedBox(height: 18),

        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => addWater(250),
              child: const Text('+250 ml'),
            ),

            FilledButton(
              onPressed: () => addWater(500),
              child: const Text('+500 ml'),
            ),

            OutlinedButton(
              onPressed: waterMl > 0 ? removeWater : null,
              child: const Text('-250 ml'),
            ),
          ],
        ),

        const SizedBox(height: 23),

        const Text(
          'Adjust Your Water Goal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: waterGoalLiters > 0.5
                  ? () => changeWaterGoal(-0.25)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${waterGoalLiters.toStringAsFixed(2)} L',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: waterGoalLiters < 5.0
                  ? () => changeWaterGoal(0.25)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'This is a customizable drinking-water goal, '
          'not a personalized medical hydration requirement.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  // ========================================
  // FOOD LIST
  // ========================================

  Widget buildFoodRow(int index) {
    final item = meals[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: inputBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: green),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.food.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                Text(
                  '${item.grams.toStringAsFixed(0)} g • '
                  '${item.calories.round()} kcal',
                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 4),

                Text(
                  'P: ${item.protein.toStringAsFixed(1)} g  '
                  'C: ${item.carbs.toStringAsFixed(1)} g  '
                  'F: ${item.fat.toStringAsFixed(1)} g',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Remove food',
            onPressed: () => removeFood(index),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  // ========================================
  // CLEAN UP CONTROLLERS
  // ========================================

  @override
  void dispose() {
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    gramsController.dispose();
    super.dispose();
  }

  // ========================================
  // MAIN SCREEN
  // ========================================

  @override
  Widget build(BuildContext context) {
    final grams = double.tryParse(gramsController.text) ?? 0;

    final validGrams = grams.isFinite && grams > 0 ? grams : 0.0;

    final previewFactor = validGrams / 100;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: const Text(
          'FitReady',
          style: TextStyle(
            color: green,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.fitness_center),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Daily Fitness Companion',
                  style: TextStyle(color: Colors.white70, fontSize: 17),
                ),

                const SizedBox(height: 24),

                // =================================
                // SECTION 1 - BODY PROFILE
                // =================================
                section(
                  'Body Profile',
                  Column(
                    children: [
                      numberField('Age', ageController),

                      numberField('Weight (kg)', weightController),

                      numberField('Height (cm)', heightController),

                      DropdownButtonFormField<String>(
                        initialValue: sex,
                        decoration: const InputDecoration(
                          labelText: 'Sex (for BMR formula)',
                        ),
                        items: ['Male', 'Female']
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => sex = value);
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue: activity,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Activity Level',
                        ),
                        items: activityFactors.keys
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => activity = value);
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: calculateCalories,
                          style: FilledButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text('CALCULATE DAILY CALORIES'),
                        ),
                      ),
                    ],
                  ),
                ),

                // =================================
                // SECTION 2 - FITNESS RESULTS
                // Calories + Macros + Water
                // =================================
                if (dailyCalories != null && bmr != null)
                  section(
                    'Your Fitness Results',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // CALORIE RESULT
                        Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: green,
                                size: 45,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                '${dailyCalories!.round()} kcal/day',
                                style: const TextStyle(
                                  color: green,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const Text(
                                'Estimated maintenance calories',
                                style: TextStyle(color: Colors.white70),
                              ),

                              const SizedBox(height: 12),

                              Text('BMR: ${bmr!.round()} kcal/day'),
                            ],
                          ),
                        ),

                        const Divider(height: 40),

                        // DAILY MACRO TARGETS
                        const Text(
                          'Daily Nutrition Targets',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 7),

                        const Text(
                          'Example distribution: '
                          '25% protein, 45% carbs, 30% fat.',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),

                        const SizedBox(height: 18),

                        Row(
                          children: [
                            statBox(
                              'Protein',
                              '${dailyProteinTarget.round()} g',
                            ),

                            const SizedBox(width: 8),

                            statBox('Carbs', '${dailyCarbsTarget.round()} g'),

                            const SizedBox(width: 8),

                            statBox('Fats', '${dailyFatTarget.round()} g'),
                          ],
                        ),

                        const Divider(height: 40),

                        // NUTRITION PROGRESS
                        const Text(
                          'Daily Nutrition Progress',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        progressRow(
                          'Calories',
                          totalCalories,
                          dailyCalories!,
                          'kcal',
                        ),

                        progressRow(
                          'Protein',
                          totalProtein,
                          dailyProteinTarget,
                          'g',
                        ),

                        progressRow('Carbs', totalCarbs, dailyCarbsTarget, 'g'),

                        progressRow('Fats', totalFat, dailyFatTarget, 'g'),

                        Text(
                          totalCalories <= dailyCalories!
                              ? '${(dailyCalories! - totalCalories).round()} kcal below estimated maintenance'
                              : '${(totalCalories - dailyCalories!).round()} kcal above estimated maintenance',
                          style: const TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // WATER TRACKER IN SAME CARD
                        buildWaterTracker(),

                        const SizedBox(height: 15),

                        const Text(
                          'Nutrition targets are estimates, '
                          'not personalized dietary requirements.',
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                // =================================
                // SECTION 3 - FOOD & NUTRITION
                // =================================
                section(
                  'Food & Nutrition',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select a food and enter the quantity '
                        'you consumed.',
                        style: TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<Food>(
                        initialValue: selectedFood,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Food',
                          prefixIcon: Icon(Icons.restaurant_menu),
                        ),
                        items: foodCatalog
                            .map(
                              (food) => DropdownMenuItem(
                                value: food,
                                child: Text(
                                  food.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (food) {
                          if (food != null) {
                            setState(() {
                              selectedFood = food;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: gramsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Quantity (grams)',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Nutrition Preview',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          statBox(
                            'Calories',
                            '${(selectedFood.calories * previewFactor).round()}',
                          ),

                          const SizedBox(width: 8),

                          statBox(
                            'Protein',
                            '${(selectedFood.protein * previewFactor).toStringAsFixed(1)} g',
                          ),

                          const SizedBox(width: 8),

                          statBox(
                            'Carbs',
                            '${(selectedFood.carbs * previewFactor).toStringAsFixed(1)} g',
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          statBox(
                            'Fat',
                            '${(selectedFood.fat * previewFactor).toStringAsFixed(1)} g',
                          ),
                          const SizedBox(width: 8),
                          const Spacer(),
                          const SizedBox(width: 8),
                          const Spacer(),
                        ],
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: addSelectedFood,
                          icon: const Icon(Icons.add),
                          label: const Text('ADD SELECTED FOOD'),
                          style: FilledButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Today\'s Meals',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (meals.isEmpty)
                        const Text(
                          'No foods added yet.',
                          style: TextStyle(color: Colors.white54),
                        ),

                      ...List.generate(
                        meals.length,
                        (index) => buildFoodRow(index),
                      ),

                      const Divider(height: 35),

                      // TOTAL FOOD NUTRITION
                      const Text(
                        'Daily Food Totals',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          statBox('Calories', '${totalCalories.round()}'),

                          const SizedBox(width: 8),

                          statBox(
                            'Protein',
                            '${totalProtein.toStringAsFixed(1)} g',
                          ),

                          const SizedBox(width: 8),

                          statBox(
                            'Carbs',
                            '${totalCarbs.toStringAsFixed(1)} g',
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          statBox('Fat', '${totalFat.toStringAsFixed(1)} g'),
                          const SizedBox(width: 8),
                          const Spacer(),
                          const SizedBox(width: 8),
                          const Spacer(),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                const Center(
                  child: Text(
                    'FitReady • Your Daily Fitness Companion',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
