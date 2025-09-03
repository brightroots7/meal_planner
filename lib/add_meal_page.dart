import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/meal.dart';
import 'Meal Planner Controller.dart';
import 'models/ingredients.dart';

class AddMealPage extends StatefulWidget {
  final Meal? meal;
  final int? index;

  const AddMealPage({super.key, this.meal, this.index});

  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedCategory;

  final List<Ingredient> _ingredients = [];
  final _ingredientNameController = TextEditingController();
  final _ingredientQtyController = TextEditingController();
  String _selectedUnit = 'g';

  @override
  void initState() {
    super.initState();
    final controller = Get.find<MealPlannerController>();

    if (widget.meal != null) {
      // Editing existing meal
      _titleController.text = widget.meal!.title;
      _selectedDate = widget.meal!.date;
      _selectedTime = TimeOfDay.fromDateTime(widget.meal!.date);
      _selectedCategory = widget.meal!.category;
      _notesController.text = widget.meal!.notes ?? '';
      _ingredients.addAll(widget.meal!.ingredients);
    } else {
      // Adding new meal
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }
  }

  void _addIngredient() {
    if (_ingredientNameController.text.isNotEmpty &&
        _ingredientQtyController.text.isNotEmpty) {
      setState(() {
        _ingredients.add(
          Ingredient(
            name: _ingredientNameController.text,
            unit: _selectedUnit,
            quantity: double.tryParse(_ingredientQtyController.text) ?? 0,
          ),
        );
      });
      _ingredientNameController.clear();
      _ingredientQtyController.clear();
      FocusScope.of(context).requestFocus(FocusNode());
    }
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients.removeAt(index);
    });
  }

  void _saveMeal() {
    if (_formKey.currentState!.validate() &&
        _selectedDate != null &&
        _selectedTime != null &&
        _ingredients.isNotEmpty) {

      // Combine date and time
      final combinedDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final meal = Meal(
        title: _titleController.text,
        date: combinedDateTime,
        ingredients: List.from(_ingredients),
        category: _selectedCategory,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      final controller = Get.find<MealPlannerController>();

      if (widget.index != null) {
        controller.updateMeal(widget.index!, meal);
      } else {
        controller.addMeal(meal);
      }

      // Reset form if not editing
      if (widget.meal == null) {
        _titleController.clear();
        _notesController.clear();
        _ingredients.clear();
        _selectedCategory = null;
        setState(() {});
      }

      // Confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Meal ${widget.meal != null ? 'updated' : 'saved'} successfully ✅")),
      );

      Get.back(); // Return to meal list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields and add at least one ingredient")),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MealPlannerController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal != null ? "Edit Meal" : "Add Meal"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Meal Title *",
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                val == null || val.isEmpty ? "Enter a meal title" : null,
              ),
              const SizedBox(height: 16),

              // Date and Time Selection
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: "Date *",
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedDate != null
                                ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                                : "Select date"),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: "Time *",
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedTime != null
                                ? _selectedTime!.format(context)
                                : "Select time"),
                            const Icon(Icons.access_time),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(),
                ),
                items: controller.categories
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Ingredients Section
              const Text(
                "Ingredients *",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Current Ingredients List
              if (_ingredients.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: _ingredients.asMap().entries.map((entry) {
                        final index = entry.key;
                        final ing = entry.value;
                        return ListTile(
                          title: Text(ing.name),
                          subtitle: Text("${ing.quantity} ${ing.unit}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeIngredient(index),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Add Ingredient Form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _ingredientNameController,
                        decoration: const InputDecoration(
                          labelText: "Ingredient Name",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ingredientQtyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "Quantity",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedUnit,
                              decoration: const InputDecoration(
                                labelText: "Unit",
                                border: OutlineInputBorder(),
                              ),
                              items: controller.commonUnits
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedUnit = newValue!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _addIngredient,
                        icon: const Icon(Icons.add),
                        label: const Text("Add Ingredient"),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _saveMeal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.meal != null ? "Update Meal" : "Save Meal"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}