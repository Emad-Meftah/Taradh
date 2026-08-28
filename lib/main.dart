import 'package:flutter/material.dart';
import 'package:debt_manager/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase and local DB here later
  // await Firebase.initializeApp();
  runApp(const MyApp());
}
