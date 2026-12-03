import 'package:flutter/material.dart';
import 'app.dart';
import 'core/error_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GlobalErrorHandler.initialize();
  runApp(const RyvnApp());
}
