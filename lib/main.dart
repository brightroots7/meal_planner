import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:meal_planner/Meal%20Planner%20Controller.dart';

import 'MealPlannerPage.dart';

void main() {
  runApp(MealPlannerApp());
}

class MealPlannerApp extends StatelessWidget {
   MealPlannerApp({super.key});
final controller = Get.put(MealPlannerController());
  @override
  Widget build(BuildContext context) {
    return
      GetMaterialApp(
      title: 'Meal Planner',
      theme: ThemeData(primarySwatch: Colors.green),
      home: MealPlannerPage(),
    );
  }
}
