import 'ingredients.dart';

class Meal {
  final String title;
  final DateTime date;
  final List<Ingredient> ingredients;
  final String? notes;
  final String? category; // breakfast, lunch, dinner, etc.

  Meal({
    required this.title,
    required this.date,
    required this.ingredients,
    this.notes,
    this.category,
  });

  Meal copyWith({
    String? title,
    DateTime? date,
    List<Ingredient>? ingredients,
    String? notes,
    String? category,
  }) {
    return Meal(
      title: title ?? this.title,
      date: date ?? this.date,
      ingredients: ingredients ?? this.ingredients,
      notes: notes ?? this.notes,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date.millisecondsSinceEpoch,
      'ingredients': ingredients.map((x) => x.toMap()).toList(),
      'notes': notes,
      'category': category,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      title: map['title'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      ingredients: List<Ingredient>.from(
          map['ingredients']?.map((x) => Ingredient.fromMap(x)) ?? const []),
      notes: map['notes'],
      category: map['category'],
    );
  }
}