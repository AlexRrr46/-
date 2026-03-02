
import 'package:hive/hive.dart';

part 'exercise_set.g.dart';

@HiveType(typeId: 2)
class ExerciseSet extends HiveObject {
  @HiveField(0)
  int index;

  @HiveField(1)
  bool done;

  @HiveField(2)
  int? repsDone;

  @HiveField(3)
  double? weight;

  ExerciseSet({
    required this.index,
    this.done = false,
    this.repsDone,
    this.weight,
  });
}
