
import 'package:hive/hive.dart';
import 'exercise.dart';

part 'workout.g.dart';

@HiveType(typeId: 0)
class Workout extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  List<Exercise> exercises;

  @HiveField(4, defaultValue: 0xFF2196F3)
  int color;

  @HiveField(5)
  String? imagePath;

  Workout({
    required this.id,
    required this.name,
    required this.date,
    required this.exercises,
    this.color = 0xFF2196F3,
    this.imagePath,
  });
}
