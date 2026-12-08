import 'package:flutter_sdd_boilerplate/bootstrap.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';

/// flutter run --flavor dev -t lib/main_dev.dart
Future<void> main() => bootstrap(Environment.dev());
