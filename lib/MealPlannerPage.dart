import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'Meal Planner Controller.dart';
import 'add_meal_page.dart';
import 'grocery_list_page.dart';
import 'models/meal.dart';

class MealPlannerPage extends StatelessWidget {
  final MealPlannerController controller = Get.put(MealPlannerController());

  MealPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meal Planner"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // Add calendar view functionality
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.meals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_menu, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  "No meals planned yet",
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  "Tap the + button to add your first meal",
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        // Group meals by date
        final Map<String, List<Meal>> mealsByDate = {};
        for (var meal in controller.meals) {
          final dateKey = DateFormat('yyyy-MM-dd').format(meal.date);
          if (!mealsByDate.containsKey(dateKey)) {
            mealsByDate[dateKey] = [];
          }
          mealsByDate[dateKey]!.add(meal);
        }

        final sortedDates = mealsByDate.keys.toList()..sort((a, b) => b.compareTo(a));

        return ListView.builder(
          itemCount: sortedDates.length,
          itemBuilder: (context, index) {
            final date = sortedDates[index];
            final dateMeals = mealsByDate[date]!;
            final displayDate = DateFormat('EEEE, MMMM d').format(DateTime.parse(date));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    displayDate,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ...dateMeals.map((meal) {
                  return Dismissible(
                    key: Key(meal.title + meal.date.toString()),
                    background: Container(color: Colors.red),
                    secondaryBackground: Container(color: Colors.blue),
                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.endToStart) {
                        // Edit meal
                        Get.to(() => AddMealPage(meal: meal, index: controller.meals.indexOf(meal)));
                        return false;
                      } else {
                        // Delete meal
                        return await showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text("Confirm Delete"),
                              content: Text("Are you sure you want to delete ${meal.title}?"),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            );
                          },
                        );
                      }
                    },
                    onDismissed: (direction) {
                      if (direction == DismissDirection.startToEnd) {
                        controller.removeMeal(controller.meals.indexOf(meal));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("${meal.title} deleted")),
                        );
                      }
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getCategoryColor(meal.category),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getCategoryIcon(meal.category),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          meal.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (meal.category != null) Text(meal.category!),
                            Text("${meal.ingredients.length} ingredients"),
                            if (meal.notes != null && meal.notes!.isNotEmpty)
                              Text(meal.notes!, style: TextStyle(fontStyle: FontStyle.italic)),
                          ],
                        ),
                        trailing: Text(
                          DateFormat('h:mm a').format(meal.date),
                          style: const TextStyle(color: Colors.grey),
                        ),
                        onTap: () {
                          // Show meal details
                          _showMealDetails(context, meal);
                        },
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      }),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "grocery",
            onPressed: () => Get.to(() =>  GroceryListPage()),
            child: const Icon(Icons.shopping_cart),
            backgroundColor: Colors.orange,
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "add",
            onPressed: () => Get.to(() => const AddMealPage()),
            child: const Icon(Icons.add),
            backgroundColor: Colors.teal,
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case 'Breakfast':
        return Colors.orange;
      case 'Lunch':
        return Colors.green;
      case 'Dinner':
        return Colors.purple;
      case 'Snack':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case 'Breakfast':
        return Icons.breakfast_dining;
      case 'Lunch':
        return Icons.lunch_dining;
      case 'Dinner':
        return Icons.dinner_dining;
      case 'Snack':
        return Icons.local_cafe;
      default:
        return Icons.restaurant;
    }
  }

  void _showMealDetails(BuildContext context, Meal meal) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(meal.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (meal.category != null) Text("Category: ${meal.category!}"),
                Text("Date: ${DateFormat('EEEE, MMMM d, y').format(meal.date)}"),
                Text("Time: ${DateFormat('h:mm a').format(meal.date)}"),
                const SizedBox(height: 16),
                const Text("Ingredients:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...meal.ingredients.map((ing) =>
                    Text("• ${ing.quantity} ${ing.unit} ${ing.name}")),
                if (meal.notes != null && meal.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text("Notes:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(meal.notes!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }
}