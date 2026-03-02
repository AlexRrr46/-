
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';

class AddExerciseScreen extends StatefulWidget {
  final Function(Exercise) onSave;

  const AddExerciseScreen({super.key, required this.onSave});

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _nameController = TextEditingController();
  final _setsController = TextEditingController(text: '4');
  final _repsController = TextEditingController(text: '12');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить упражнение')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Название упражнения',
                  hintText: 'Присед, Жим лежа...',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Expanded(child: _buildInputCounter('Подходы', _setsController)),
                   const SizedBox(width: 20),
                   Expanded(child: _buildInputCounter('Повторения', _repsController)),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveExercise,
                  child: const Text('Добавить', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCounter(String label, TextEditingController controller) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () {
                int val = int.tryParse(controller.text) ?? 0;
                if (val > 1) {
                  controller.text = (val - 1).toString();
                }
              },
            ),
            SizedBox(
              width: 50,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                 int val = int.tryParse(controller.text) ?? 0;
                 controller.text = (val + 1).toString();
              },
            ),
          ],
        ),
      ],
    );
  }

  void _saveExercise() {
    if (_nameController.text.isEmpty) return;

    final sets = int.tryParse(_setsController.text) ?? 4;
    final reps = int.tryParse(_repsController.text) ?? 12;

    final setsList = List.generate(
      sets,
      (index) => ExerciseSet(index: index + 1),
    );

    final exercise = Exercise(
      name: _nameController.text,
      targetSets: sets,
      targetReps: reps,
      sets: setsList,
    );

    widget.onSave(exercise);
    Navigator.pop(context);
  }
}
