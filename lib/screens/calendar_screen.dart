
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/workout.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/workout.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';
import 'workout_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Календарь')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Workout>('workouts').listenable(),
        builder: (context, Box<Workout> box, _) {
          final workouts = box.values.toList();
          
          return Column(
            children: [
              TableCalendar(
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Месяц',
                  CalendarFormat.twoWeeks: '2 недели',
                  CalendarFormat.week: 'Неделя',
                },
                locale: 'ru_RU',
                firstDay: DateTime.utc(2020, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                eventLoader: (day) {
                  return workouts.where((w) => isSameDay(w.date, day)).toList();
                },
                calendarStyle: const CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.deepPurple, 
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                     if (events.isEmpty) return null;
                     return Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: events.take(3).map((event) {
                         final w = event as Workout;
                         return Container(
                           margin: const EdgeInsets.symmetric(horizontal: 1.5),
                           width: 7,
                           height: 7,
                           decoration: BoxDecoration(
                             shape: BoxShape.circle,
                             color: Color(w.color),
                           ),
                         );
                       }).toList(),
                     );
                  },
                ),
              ),
              const SizedBox(height: 8.0),
              Expanded(
                child: _buildEventList(workouts),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddOptionsDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEventList(List<Workout> allWorkouts) {
    final selectedWorkouts = allWorkouts
        .where((w) => isSameDay(w.date, _selectedDay))
        .toList();

    if (selectedWorkouts.isEmpty && _selectedDay != null) {
      return const Center(child: Text("Нет тренировок в этот день"));
    }

    return ListView.builder(
      itemCount: selectedWorkouts.length,
      itemBuilder: (context, index) {
        final workout = selectedWorkouts[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(workout.color),
              backgroundImage: workout.imagePath != null 
                  ? FileImage(File(workout.imagePath!)) 
                  : null,
              radius: 20, // Optional: adjust size
            ),
            title: Text(workout.name),
            onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkoutScreen(workout: workout),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showAddOptionsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить тренировку'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.add, color: Colors.blue),
                title: const Text('Создать новую'),
                onTap: () {
                  Navigator.pop(context);
                  _showCreateWorkoutDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy, color: Colors.orange),
                title: const Text('Скопировать существующую'),
                onTap: () {
                  Navigator.pop(context);
                  _showCopyWorkoutDialog();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateWorkoutDialog() {
     final TextEditingController controller = TextEditingController();
    int selectedColor = 0xFF2196F3; // Default Blue
    String? selectedImagePath;
    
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
                        ...colors.map((color) {
                        return GestureDetector(
                          onTap: () => setState(() {
                             selectedColor = color;
                             selectedImagePath = null;
                          }),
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
                        date: _selectedDay ?? DateTime.now(), // Use selected day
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

  void _showCopyWorkoutDialog() {
    final box = Hive.box<Workout>('workouts');
    final workouts = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Выберите для копирования'),
          content: SizedBox(
            width: double.maxFinite,
            child: workouts.isEmpty 
              ? const Text('Нет тренировок для копирования')
              : ListView.builder(
                shrinkWrap: true,
                itemCount: workouts.length,
                itemBuilder: (context, index) {
                  final w = workouts[index];
                  return ListTile(
                    leading: CircleAvatar(backgroundColor: Color(w.color), radius: 10),
                    title: Text(w.name),
                    subtitle: Text('${w.exercises.length} упр.'),
                    onTap: () {
                       Navigator.pop(context);
                       _showEditCopyDialog(w); // Open edit dialog instead of immediate copy
                    },
                  );
                },
              ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
          ],
        );
      },
    );
  }

  void _showEditCopyDialog(Workout original) {
    final TextEditingController controller = TextEditingController(text: original.name);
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
                     const Text('Вы можете изменить название перед копированием:'),
                     const SizedBox(height: 10),
                     TextField(
                      controller: controller,
                      decoration: const InputDecoration(labelText: 'Название'),
                      autofocus: true,
                    ),
                    const SizedBox(height: 20),
                    const Text('Выберите цвет или фото:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        // Image Picker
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
                        // Colors
                        ...colors.map((color) {
                          return GestureDetector(
                            onTap: () => setState(() {
                               selectedColor = color;
                               selectedImagePath = null;
                            }),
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
                      _performCopy(original, controller.text, selectedColor, selectedImagePath);
                      Navigator.pop(context);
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

  void _performCopy(Workout original, String newName, int newColor, String? newImagePath) {
     final newWorkout = Workout(
      id: const Uuid().v4(),
      name: newName,
      date: _selectedDay ?? DateTime.now(), // Target selected day
      color: newColor,
      imagePath: newImagePath,
      exercises: original.exercises.map((e) {
        return Exercise(
          name: e.name,
          targetSets: e.targetSets,
          targetReps: e.targetReps,
          note: e.note,
          sets: e.sets.map((s) {
            return ExerciseSet(
              index: s.index,
              done: false, // Reset done
              repsDone: null, 
              weight: s.weight, 
            );
          }).toList(),
        );
      }).toList(),
    );
    Hive.box<Workout>('workouts').add(newWorkout);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Тренировка скопирована!')),
    );
  }
}
