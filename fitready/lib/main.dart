import 'package:flutter/material.dart';

import 'fitready_data.dart';
import 'nutrition_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitReadyApp());
}

// ========================================
// FITREADY COLORS
// ========================================

const Color green = Color(0xFF69E69A);
const Color background = Color(0xFF101417);
const Color cardColor = Color(0xFF1C252B);
const Color inputColor = Color(0xFF263038);
const Color waterBlue = Color(0xFF38BDF8);

// ========================================
// MAIN APPLICATION
// ========================================

class FitReadyApp extends StatefulWidget {
  const FitReadyApp({super.key});

  @override
  State<FitReadyApp> createState() => _FitReadyAppState();
}

class _FitReadyAppState extends State<FitReadyApp> {
  final FitReadyData data = FitReadyData();

  // Load locally saved data once at startup.
  late final Future<void> loading = data.loadState();

  @override
  void dispose() {
    data.dispose();
    super.dispose();
  }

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
          fillColor: inputColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),

      home: FutureBuilder<void>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Text(
                  'Could not load FitReady data: '
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return FitnessDashboard(data: data);
        },
      ),
    );
  }
}

// ========================================
// PAGE 1 - FITNESS DASHBOARD
// ========================================

class FitnessDashboard extends StatefulWidget {
  final FitReadyData data;

  const FitnessDashboard({super.key, required this.data});

  @override
  State<FitnessDashboard> createState() => _FitnessDashboardState();
}

class _FitnessDashboardState extends State<FitnessDashboard> {
  // ======================================
  // BODY PROFILE CONTROLLERS
  // ======================================

  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();

  String sex = 'Male';
  String activity = 'Moderately active';

  // Restore inputs from SharedPreferences data.
  @override
  void initState() {
    super.initState();

    final data = widget.data;

    ageController.text = data.age?.toString() ?? '';

    weightController.text = data.weight?.toString() ?? '';

    heightController.text = data.height?.toString() ?? '';

    sex = data.sex;
    activity = data.activity;
  }

  // ======================================
  // CALCULATE DAILY CALORIES
  // ======================================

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid body information.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    // Calculations happen in FitReadyData.
    widget.data.updateProfile(
      newAge: age,
      newWeight: weight,
      newHeight: height,
      newSex: sex,
      newActivity: activity,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily calories calculated successfully!')),
    );
  }

  // ======================================
  // NAVIGATION TO PAGE 2
  // ======================================

  void openNutritionPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NutritionPage(data: widget.data)),
    );
  }

  // ======================================
  // REUSABLE SECTION CARD
  // ======================================

  Widget section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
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

  // ======================================
  // BODY PROFILE INPUT FIELD
  // ======================================

  Widget inputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // ======================================
  // RESULT STAT CARD
  // ======================================

  Widget statBox(String title, String value, {Color color = green}) {
    return Container(
      width: 145,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: inputColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 10),

          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================
  // NUTRITION PROGRESS BAR
  // ======================================

  Widget progressRow(
    String label,
    double current,
    double target,
    String unit, {
    Color color = green,
  }) {
    final progress = target > 0
        ? (current / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),

              Text(
                '${current.toStringAsFixed(1)} / '
                '${target.toStringAsFixed(1)} $unit',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: const Color(0xFF34424A),
              valueColor: AlwaysStoppedAnimation<Color>(
                current > target ? Colors.orangeAccent : color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================
  // BODY PROFILE SECTION
  // ======================================

  Widget buildBodyProfile(FitReadyData data) {
    return section(
      'Body Profile',
      Column(
        children: [
          inputField('Age', ageController),

          inputField('Weight (kg)', weightController),

          inputField('Height (cm)', heightController),

          DropdownButtonFormField<String>(
            initialValue: sex,
            decoration: const InputDecoration(
              labelText: 'Sex (for BMR formula)',
            ),
            items: ['Male', 'Female']
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => sex = value);
              }
            },
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            initialValue: activity,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Activity Level'),
            items: data.activityFactors.keys
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(value, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => activity = value);
              }
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: calculateCalories,
              icon: const Icon(Icons.calculate),
              label: const Text('CALCULATE DAILY CALORIES'),
              style: FilledButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================
  // DAILY FITNESS RESULTS
  // ======================================

  Widget buildFitnessResults(FitReadyData data) {
    return section(
      'Your Fitness Results',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DAILY CALORIES
          Center(
            child: Column(
              children: [
                const Icon(Icons.local_fire_department, color: green, size: 45),

                const SizedBox(height: 12),

                Text(
                  '${data.dailyCalories!.round()} kcal/day',
                  style: const TextStyle(
                    color: green,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Estimated maintenance calories',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 12),

                Text('BMR: ${data.bmr!.round()} kcal/day'),
              ],
            ),
          ),

          const Divider(height: 40),

          // MACRONUTRIENT TARGETS
          const Text(
            'Daily Nutrition Targets',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Example split: 25% protein, '
            '45% carbohydrates, 30% fat.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),

          const SizedBox(height: 18),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              statBox('Protein', '${data.proteinTarget.round()} g'),

              statBox('Carbs', '${data.carbsTarget.round()} g'),

              statBox('Fats', '${data.fatTarget.round()} g'),
            ],
          ),

          const Divider(height: 40),

          // FOOD NUTRITION PROGRESS
          const Text(
            'Daily Nutrition Progress',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          progressRow(
            'Calories',
            data.totalCalories,
            data.dailyCalories!,
            'kcal',
          ),

          progressRow('Protein', data.totalProtein, data.proteinTarget, 'g'),

          progressRow('Carbs', data.totalCarbs, data.carbsTarget, 'g'),

          progressRow('Fats', data.totalFat, data.fatTarget, 'g'),

          const SizedBox(height: 8),

          Text(
            data.totalCalories <= data.dailyCalories!
                ? '${(data.dailyCalories! - data.totalCalories).round()} kcal below estimated maintenance'
                : '${(data.totalCalories - data.dailyCalories!).round()} kcal above estimated maintenance',
            style: const TextStyle(color: green, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ======================================
  // FOOD & WATER SUMMARY
  // ======================================

  Widget buildDailySummary(FitReadyData data) {
    return section(
      'Daily Nutrition & Hydration',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              statBox('Food Calories', '${data.totalCalories.round()} kcal'),

              statBox('Meals Added', '${data.meals.length}'),

              statBox(
                'Water Consumed',
                '${data.waterLiters.toStringAsFixed(2)} L',
                color: waterBlue,
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'Daily Water Progress',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          progressRow(
            'Water',
            data.waterLiters,
            data.waterGoalLiters,
            'L',
            color: waterBlue,
          ),

          const Divider(height: 35),

          const Text(
            'Recently Added Food',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          if (data.meals.isEmpty)
            const Text(
              'No food recorded yet.',
              style: TextStyle(color: Colors.white60),
            ),

          ...data.meals.reversed
              .take(5)
              .map(
                (meal) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: inputColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.restaurant, color: green),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal.food.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${meal.grams.toStringAsFixed(0)} g • '
                              '${meal.calories.round()} kcal',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  // ======================================
  // CLEANUP
  // ======================================

  @override
  void dispose() {
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }

  // ======================================
  // MAIN PAGE BUILD
  // ======================================

  @override
  Widget build(BuildContext context) {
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
            child: Icon(Icons.fitness_center, color: green),
          ),
        ],
      ),

      // Rebuild whenever shared data changes.
      body: AnimatedBuilder(
        animation: widget.data,
        builder: (context, _) {
          final data = widget.data;

          return SingleChildScrollView(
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

                    const SizedBox(height: 22),

                    // NAVIGATION BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: openNutritionPage,
                        icon: const Icon(Icons.restaurant_menu),
                        label: const Text('OPEN NUTRITION & WATER'),
                        style: FilledButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // BODY PROFILE
                    buildBodyProfile(data),

                    // DAILY CALORIE RESULTS
                    if (data.dailyCalories != null && data.bmr != null)
                      buildFitnessResults(data),

                    // FOOD & WATER SUMMARY
                    buildDailySummary(data),

                    const SizedBox(height: 20),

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
          );
        },
      ),
    );
  }
}
