
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';
import 'workout_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';
import 'workout_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои Тренировки'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarScreen()),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Workout>('workouts').listenable(),
        builder: (context, Box<Workout> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('Нет тренировок. Нажми + чтобы добавить!'));
          }

          // Sort by date descending
          final workouts = box.values.toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(workout.color),
                    backgroundImage: workout.imagePath != null 
                        ? FileImage(File(workout.imagePath!)) 
                        : null,
                    radius: 20,
                    child: workout.imagePath == null 
                        ? null 
                        : null, // Don't show anything if image is there
                  ),
                  title: Text(workout.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('dd MMM yyyy, HH:mm', 'ru').format(workout.date)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkoutScreen(workout: workout),
                      ),
                    );
                  },
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Удалить тренировку?'),
                            content: const Text('Вы точно хотите удалить эту тренировку?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Отмена'),
                              ),
                              TextButton(
                                onPressed: () {
                                  workout.delete();
                                  Navigator.pop(context);
                                },
                                child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      } else if (value == 'copy') {
                        // Show copy dialog
                        // Need function to show dialog
                        _showCopyDialog(context, workout);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'copy',
                        child: Row(
                          children: [
                            Icon(Icons.copy, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Копировать'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Удалить'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showCreateWorkoutDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCopyDialog(BuildContext context, Workout original) {
    final TextEditingController nameController = TextEditingController(text: original.name);
    DateTime selectedDate = DateTime.now();
    int selectedColor = original.color;
    String? selectedImagePath = original.imagePath;

    final List<int> colors = [
      0xFF2196F3, 0xFFF44336, 0xFF4CAF50, 0xFFFFEB3B, 
      0xFF9C27B0, 0xFFFF9800, 0xFF795548, 0xFF607D8B,
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Копирование тренировки'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Название'),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      title: Text("Дата: ${DateFormat('dd.MM.yyyy').format(selectedDate)}"),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          locale: const Locale('ru', 'RU'),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text('Выберите цвет или фото:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        // Image Picker Option
                        GestureDetector(
                          onTap: () async {
                            final ImagePicker picker = ImagePicker();
                            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                            
                            if (image != null) {
                              final directory = await getApplicationDocumentsDirectory();
                              final String fileName = '${const Uuid().v4()}${p.extension(image.path)}';
                              final String localPath = p.join(directory.path, fileName);
                              
                              await File(image.path).copy(localPath);
                              
                              setState(() {
                                selectedImagePath = localPath;
                                selectedColor = 0;
                              });
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                              image: selectedImagePath != null 
                                  ? DecorationImage(
                                      image: FileImage(File(selectedImagePath!)),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              border: Border.all(
                                color: selectedImagePath != null ? Colors.black : Colors.grey, 
                                width: selectedImagePath != null ? 3 : 1
                              ),
                            ),
                            child: selectedImagePath == null 
                                ? const Icon(Icons.camera_alt, color: Colors.grey, size: 20) 
                                : null,
                          ),
                        ),
                        // Color Options
                        ...colors.map((color) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedColor = color;
                                selectedImagePath = null; 
                              });
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(color),
                                shape: BoxShape.circle,
                                border: (selectedColor == color && selectedImagePath == null)
                                    ? Border.all(color: Colors.black, width: 3) 
                                    : null,
                              ),
                              child: (selectedColor == color && selectedImagePath == null)
                                 ? const Icon(Icons.check, color: Colors.white) 
                                 : null,
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      final newWorkout = Workout(
                        id: const Uuid().v4(),
                        name: nameController.text,
                        date: selectedDate,
                        color: selectedColor,
                        imagePath: selectedImagePath,
                        exercises: original.exercises.map((e) {
                          return Exercise(
                            name: e.name,
                            targetSets: e.targetSets,
                            targetReps: e.targetReps,
                            note: e.note, // Copy note
                            sets: e.sets.map((s) {
                              return ExerciseSet(
                                index: s.index,
                                done: false,
                                repsDone: null,
                                weight: s.weight,
                              );
                            }).toList(),
                          );
                        }).toList(),
                      );
                      Hive.box<Workout>('workouts').add(newWorkout);
                      
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Тренировка скопирована!')),
                      );
                    }
                  },
                  child: const Text('Скопировать'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCreateWorkoutDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    int selectedColor = 0xFF2196F3; // Default Blue
    String? selectedImagePath;
    
    final List<int> colors = [
      0xFF2196F3, // Blue
      0xFFF44336, // Red
      0xFF4CAF50, // Green
      0xFFFFEB3B, // Yellow
      0xFF9C27B0, // Purple
      0xFFFF9800, // Orange
      0xFF795548, // Brown
      0xFF607D8B, // Blue Grey
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Новая тренировка'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(hintText: 'Название (например, День ног)'),
                      autofocus: true,
                    ),
                    const SizedBox(height: 20),
                    
                    const SizedBox(height: 20),
                    const Text('Выберите цвет или фото:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        // Image Picker Option
                        GestureDetector(
                          onTap: () async {
                            final ImagePicker picker = ImagePicker();
                            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                            
                            if (image != null) {
                              final directory = await getApplicationDocumentsDirectory();
                              final String fileName = '${const Uuid().v4()}${p.extension(image.path)}';
                              final String localPath = p.join(directory.path, fileName);
                              
                              await File(image.path).copy(localPath);
                              
                              setState(() {
                                selectedImagePath = localPath;
                                selectedColor = 0; // Reset color selection visually (or keep as background)
                              });
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                              image: selectedImagePath != null 
                                  ? DecorationImage(
                                      image: FileImage(File(selectedImagePath!)),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              border: Border.all(
                                color: selectedImagePath != null ? Colors.black : Colors.grey, 
                                width: selectedImagePath != null ? 3 : 1
                              ),
                            ),
                            child: selectedImagePath == null 
                                ? const Icon(Icons.camera_alt, color: Colors.grey, size: 20) 
                                : null,
                          ),
                        ),
                        // Color Options
                        ...colors.map((color) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedColor = color;
                                selectedImagePath = null; // Clear image if color is picked
                              });
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(color),
                                shape: BoxShape.circle,
                                border: (selectedColor == color && selectedImagePath == null)
                                    ? Border.all(color: Colors.black, width: 3) 
                                    : null,
                              ),
                              child: (selectedColor == color && selectedImagePath == null)
                                 ? const Icon(Icons.check, color: Colors.white) 
                                 : null,
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      final workout = Workout(
                        id: const Uuid().v4(),
                        name: controller.text,
                        date: DateTime.now(),
                        exercises: [],
                        color: selectedColor,
                        imagePath: selectedImagePath,
                      );
                      Hive.box<Workout>('workouts').add(workout);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Создать'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
