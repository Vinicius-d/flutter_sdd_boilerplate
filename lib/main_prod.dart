import 'package:flutter_sdd_boilerplate/bootstrap.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';

/// flutter run --flavor prod -t lib/main_prod.dart
Future<void> main() => bootstrap(Environment.prod());
