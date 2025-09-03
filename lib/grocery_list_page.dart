import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'Meal Planner Controller.dart';

class GroceryListPage extends StatefulWidget {
  const GroceryListPage({super.key});

  @override
  State<GroceryListPage> createState() => _GroceryListPageState();
}

class _GroceryListPageState extends State<GroceryListPage> {
  final MealPlannerController controller = Get.find<MealPlannerController>();
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now().add(const Duration(days: 7)),
  );
  final Map<String, bool> _checkedItems = {};

  @override
  Widget build(BuildContext context) {
    final groceries = controller.getGroceryListForRange(_dateRange.start, _dateRange.end);
    final groceryList = groceries.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Grocery List"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () => _selectDateRange(context),
          ),
          IconButton(
            icon: const Icon(Icons.checklist),
            onPressed: () => _clearCheckedItems(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Range Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.teal.withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Selected Date Range:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "${DateFormat('MMM d, y').format(_dateRange.start)} - ${DateFormat('MMM d, y').format(_dateRange.end)}",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),

          // Grocery List
          Expanded(
            child: groceryList.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    "No groceries in selected date range",
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Try selecting a different date range",
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: groceryList.length,
              itemBuilder: (context, index) {
                final key = groceryList[index].key;
                final value = groceryList[index].value;
                final name = value['name'] as String;
                final unit = value['unit'] as String;
                final qty = value['quantity'] as double;
                final isChecked = _checkedItems[key] ?? false;

                return Dismissible(
                  key: Key(key),
                  background: Container(color: Colors.red),
                  onDismissed: (direction) {
                    setState(() {
                      _checkedItems.remove(key);
                    });
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    color: isChecked ? Colors.grey[100] : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isChecked ? Colors.teal : Colors.grey[300],
                        child: Text(
                          qty.toStringAsFixed(0),
                          style: TextStyle(
                            color: isChecked ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: isChecked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(unit),
                      trailing: Checkbox(
                        value: isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            _checkedItems[key] = value ?? false;
                          });
                        },
                      ),
                      onTap: () {
                        setState(() {
                          _checkedItems[key] = !(_checkedItems[key] ?? false);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          // Summary
          if (groceryList.isNotEmpty) ...[
            const Divider(height: 1),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total: ${groceryList.length} items",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Checked: ${_checkedItems.values.where((v) => v).length} items",
                    style: const TextStyle(color: Colors.teal),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _dateRange,
      saveText: "Apply",
      helpText: "Select Date Range for Grocery List",
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
        _checkedItems.clear(); // Clear checked items when date range changes
      });
    }
  }

  void _clearCheckedItems() {
    setState(() {
      _checkedItems.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cleared all checked items")),
    );
  }
}