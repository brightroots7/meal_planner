import 'package:get/get.dart';
import '../models/meal.dart';

class MealPlannerController extends GetxController {
  var meals = <Meal>[].obs;
  final RxList<String> categories = ['Breakfast', 'Lunch', 'Dinner', 'Snack'].obs;
  final RxList<String> commonUnits = ['g', 'kg', 'ml', 'L', 'pcs', 'cups', 'tbsp', 'tsp'].obs;

  void addMeal(Meal meal) {
    meals.add(meal);
  }

  void updateMeal(int index, Meal meal) {
    if (index >= 0 && index < meals.length) {
      meals[index] = meal;
    }
  }

  void removeMeal(int index) {
    if (index >= 0 && index < meals.length) {
      meals.removeAt(index);
    }
  }

  Map<String, Map<String,  dynamic                  >> getGroceryList() {
    return getGroceryListForRange(
      DateTime.now().subtract(const Duration(days: 365)), // 1 year ago
      DateTime.now().add(const Duration(days: 365)),      // 1 year from now
    );
  }

  Map<String, Map<String,  dynamic>> getGroceryListForRange(DateTime startDate, DateTime endDate) {
    final groceryMap = <String, Map<String,  dynamic>>{};

    // Filter meals by date range
    final filteredMeals = meals.where((meal) =>
    !meal.date.isBefore(startDate) && !meal.date.isAfter(endDate)).toList();

    for (var meal in filteredMeals) {
      for (var ing in meal.ingredients) {
        final key = "${ing.name}|${ing.unit}";

        if (!groceryMap.containsKey(key)) {
          groceryMap[key] = {'name': ing.name, 'unit': ing.unit, 'quantity': ing.quantity};
        } else {
          groceryMap[key]!['quantity'] = (groceryMap[key]!['quantity'] ?? 0) + ing.quantity;
        }
      }
    }

    return groceryMap;
  }
}