import 'package:flutter/material.dart';

import 'fitready_data.dart';

const Color green = Color(0xFF69E69A);
const Color background = Color(0xFF101417);
const Color cardColor = Color(0xFF1C252B);
const Color inputColor = Color(0xFF263038);
const Color waterBlue = Color(0xFF38BDF8);

class NutritionPage extends StatefulWidget {
  final FitReadyData data;

  const NutritionPage({super.key, required this.data});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  Food selectedFood = foodCatalog.first;

  final gramsController = TextEditingController(text: '100');

  @override
  void dispose() {
    gramsController.dispose();
    super.dispose();
  }

  void addFood() {
    final grams = double.tryParse(gramsController.text);

    if (grams == null || !grams.isFinite || grams <= 0 || grams > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity.')),
      );
      return;
    }

    widget.data.addFood(selectedFood, grams);
  }

  Widget section(String title, Widget content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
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
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text(
          'Nutrition & Hydration',
          style: TextStyle(color: green),
        ),
      ),
      body: AnimatedBuilder(
        animation: widget.data,
        builder: (context, _) {
          final data = widget.data;
          final grams = double.tryParse(gramsController.text) ?? 0;

          final factor = grams.isFinite && grams > 0 ? grams / 100 : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    // FOOD SELECTION
                    section(
                      'Food & Nutrition',
                      Column(
                        children: [
                          DropdownButtonFormField<Food>(
                            initialValue: selectedFood,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Select Food',
                            ),
                            items: foodCatalog.map((food) {
                              return DropdownMenuItem(
                                value: food,
                                child: Text(food.name),
                              );
                            }).toList(),
                            onChanged: (food) {
                              if (food != null) {
                                setState(() => selectedFood = food);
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

                          const SizedBox(height: 16),

                          Text(
                            'Calories: '
                            '${(selectedFood.calories * factor).round()} kcal',
                          ),
                          Text(
                            'Protein: '
                            '${(selectedFood.protein * factor).toStringAsFixed(1)} g',
                          ),
                          Text(
                            'Carbs: '
                            '${(selectedFood.carbs * factor).toStringAsFixed(1)} g',
                          ),
                          Text(
                            'Fat: '
                            '${(selectedFood.fat * factor).toStringAsFixed(1)} g',
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: addFood,
                              icon: const Icon(Icons.add),
                              label: const Text('ADD FOOD'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // MEAL HISTORY
                    section(
                      'Meal History',
                      Column(
                        children: [
                          if (data.meals.isEmpty)
                            const Text('No meals added yet.'),

                          ...List.generate(data.meals.length, (index) {
                            final meal = data.meals[index];

                            return ListTile(
                              title: Text(meal.food.name),
                              subtitle: Text(
                                '${meal.grams.toStringAsFixed(0)} g '
                                '- ${meal.calories.round()} kcal',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => data.removeFood(index),
                              ),
                            );
                          }),

                          const Divider(),

                          Text(
                            'Total Calories: '
                            '${data.totalCalories.round()} kcal',
                          ),
                          Text(
                            'Protein: '
                            '${data.totalProtein.toStringAsFixed(1)} g',
                          ),
                          Text(
                            'Carbs: '
                            '${data.totalCarbs.toStringAsFixed(1)} g',
                          ),
                          Text(
                            'Fat: '
                            '${data.totalFat.toStringAsFixed(1)} g',
                          ),
                        ],
                      ),
                    ),

                    // WATER TRACKER
                    section(
                      'Daily Water Tracker',
                      Column(
                        children: [
                          const Icon(
                            Icons.water_drop,
                            color: waterBlue,
                            size: 45,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            '${data.waterLiters.toStringAsFixed(2)} L',
                            style: const TextStyle(
                              color: waterBlue,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Goal: '
                            '${data.waterGoalLiters.toStringAsFixed(2)} L',
                          ),

                          const SizedBox(height: 15),

                          LinearProgressIndicator(
                            value: (data.waterLiters / data.waterGoalLiters)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                            minHeight: 12,
                            color: waterBlue,
                            backgroundColor: inputColor,
                          ),

                          const SizedBox(height: 20),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton(
                                onPressed: () => data.addWater(250),
                                child: const Text('+250 ml'),
                              ),
                              FilledButton(
                                onPressed: () => data.addWater(500),
                                child: const Text('+500 ml'),
                              ),
                              OutlinedButton(
                                onPressed: data.waterMl > 0
                                    ? data.removeWater
                                    : null,
                                child: const Text('-250 ml'),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          const Text('Adjust Water Goal'),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: data.waterGoalLiters > 0.5
                                    ? () => data.changeWaterGoal(-0.25)
                                    : null,
                                icon: const Icon(Icons.remove),
                              ),
                              Text(
                                '${data.waterGoalLiters.toStringAsFixed(2)} L',
                              ),
                              IconButton(
                                onPressed: data.waterGoalLiters < 5.0
                                    ? () => data.changeWaterGoal(0.25)
                                    : null,
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // RETURN TO DASHBOARD
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('BACK TO DASHBOARD'),
                      ),
                    ),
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
