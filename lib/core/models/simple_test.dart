// lib/core/models/simple_test.dart
import 'package:hive/hive.dart';

part 'simple_test.g.dart';  // This will be generated

@HiveType(typeId: 0)
class SimpleTest {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;

  SimpleTest({required this.id, required this.name});
}