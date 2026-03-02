
import 'package:hive/hive.dart';
import 'exercise_set.dart';

part 'exercise.g.dart';

@HiveType(typeId: 1)
class Exercise extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int targetSets;

  @HiveField(2)
  int targetReps;

  @HiveField(3)
  List<ExerciseSet> sets;

  @HiveField(4)
  String? note;

  Exercise({
    required this.name,
    required this.targetSets,
    required this.targetReps,
    required this.sets,
    this.note,
  });
}
