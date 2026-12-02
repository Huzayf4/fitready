# FitReady – Fitness & Nutrition Tracker

## Project Overview

**FitReady** is a fitness and nutrition tracking application developed using **Flutter and Dart** as part of the CSCI410 Mobile Application Development course.

The application helps users estimate their daily calorie requirements, track their food intake, monitor macronutrients, and manage daily water consumption through a simple and interactive interface.

## Main Features

### 1. Fitness Dashboard
- Enter personal information: age, weight, height, sex, and activity level.
- Calculate Basal Metabolic Rate (BMR) using the Mifflin–St Jeor equation.
- Estimate daily maintenance calorie requirements.
- Display recommended macronutrient targets for protein, carbohydrates, and fats.
- View food intake and hydration summaries.

### 2. Nutrition Tracker
- Select foods from a predefined food database.
- Enter food quantities in grams.
- Automatically calculate calories, protein, carbohydrates, and fats.
- Add and remove food entries.
- Display meal history and total nutritional intake.

### 3. Water Tracker
- Record daily water consumption.
- Add or subtract water quantities.
- Set and adjust hydration goals.
- Monitor hydration progress through a progress indicator.

### 4. Local Data Persistence
- Save user information, food entries, and water consumption locally using SharedPreferences.
- Restore saved information when the application is reopened.
- No external database or server is required.

## Technologies Used

- **Flutter:** Cross-platform application development framework.
- **Dart:** Programming language.
- **Material Design:** User interface components.
- **ChangeNotifier:** Shared application state and update notifications.
- **Navigator:** Navigation between application screens.
- **SharedPreferences:** Local data persistence.
- **JSON:** Serialization and deserialization of saved data.

## Project Structure

- **`lib/main.dart`** – Application entry point and fitness dashboard.
- **`lib/nutrition_page.dart`** – Food and water tracking interface.
- **`lib/fitready_data.dart`** – Shared data models, calculations, state management, and local storage.
- **`pubspec.yaml`** – Flutter project configuration and dependencies.

## How to Run

1. Install Flutter and set up a supported development environment.
2. Clone the repository:

   `git clone https://github.com/Huzayf4/fitready.git`

3. Open the Flutter project folder:

   `cd fitready/fitready`

4. Install dependencies:

   `flutter pub get`

5. Run the application:

   `flutter run`

   To run in Chrome:

   `flutter run -d chrome`

## Application Architecture

FitReady consists of two main screens connected through Flutter's Navigator.

Both screens share a single **FitReadyData** instance, which stores the user's profile, food history, nutrition totals, and hydration progress.

The application uses **ChangeNotifier** to notify the interface when data changes, while **SharedPreferences** saves and restores the data locally.

## Limitations

- Food nutritional values are approximate and based on a predefined catalog.
- The current meal history is not separated into individual calendar days.
- Data is stored locally rather than synchronized across devices.
- Calorie and macronutrient calculations are estimates for informational purposes.

## Academic Project

**Course:** CSCI410 – Mobile Application Development

**Project Name:** FitReady

**Platform:** Flutter / Dart

**GitHub Repository:** https://github.com/Huzayf4/fitready

---

*FitReady is an educational project demonstrating mobile interface development, application navigation, state management, nutritional calculations, and local data persistence.*
