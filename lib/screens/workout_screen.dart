
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart';

import '../widgets/exercise_widget.dart';
import '../widgets/stopwatch_widget.dart';
import 'add_exercise_screen.dart';

class WorkoutScreen extends StatefulWidget {
  final Workout workout;

  const WorkoutScreen({super.key, required this.workout});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(widget.workout.name),
            Text(
              DateFormat('dd MMM yyyy', 'ru').format(widget.workout.date),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: widget.workout.exercises.isEmpty
          ? const Center(child: Text('Нет упражнений. Добавь первое!'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: widget.workout.exercises.length,
              itemBuilder: (context, index) {
                final exercise = widget.workout.exercises[index];
                return Dismissible(
                  key: UniqueKey(), // Simplistic key for MVP
                  direction: DismissDirection.endToStart,
                  background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                  onDismissed: (direction) {
                    setState(() {
                      widget.workout.exercises.removeAt(index);
                      widget.workout.save();
                    });
                  },
                  child: ExerciseWidget(
                    exercise: exercise,
                    onSave: () {
                      widget.workout.save();
                      setState(() {}); 
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: BottomAppBar(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const StopwatchWidget(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                    iconSize: 28,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddExerciseScreen(
                          onSave: (newExercise) {
                            setState(() {
                              widget.workout.exercises.add(newExercise);
                              widget.workout.save();
                            });
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Упражнение', 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
