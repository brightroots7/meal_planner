class Ingredient {
  final String name;
  final String unit; // e.g., grams, pcs, ml
  final double quantity;

  Ingredient({
    required this.name,
    required this.unit,
    required this.quantity,
  });

  Ingredient copyWith({String? name, String? unit, double? quantity}) {
    return Ingredient(
      name: name ?? this.name,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'unit': unit,
      'quantity': quantity,
    };
  }

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      name: map['name'] ?? '',
      unit: map['unit'] ?? '',
      quantity: map['quantity']?.toDouble() ?? 0.0,
    );
  }
}