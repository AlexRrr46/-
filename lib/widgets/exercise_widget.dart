
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/exercise_set.dart';

class ExerciseWidget extends StatefulWidget {
  final Exercise exercise;
  final VoidCallback onSave;

  const ExerciseWidget({
    super.key,
    required this.exercise,
    required this.onSave,
  });

  @override
  State<ExerciseWidget> createState() => _ExerciseWidgetState();
}

class _ExerciseWidgetState extends State<ExerciseWidget> {
  // We don't need local state for exercise data as we modify the object directly.
  // But we need to ensure the widget rebuilds when data changes.

  @override
  Widget build(BuildContext context) {
    // Key problem might be that Hive list objects are reference types. 
    // If parent rebuilds, this widget gets rebuilt.
    // Let's ensure we are using the current state of the object.
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.exercise.name} ${widget.exercise.targetSets}×${widget.exercise.targetReps}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      if (widget.exercise.note != null && widget.exercise.note!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            widget.exercise.note!,
                            style: TextStyle(fontSize: 14, color: Colors.grey[700], fontStyle: FontStyle.italic),
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        widget.exercise.note != null && widget.exercise.note!.isNotEmpty 
                            ? Icons.comment 
                            : Icons.comment_outlined,
                        size: 20,
                        color: Colors.blueGrey,
                      ),
                      onPressed: () {
                         _showEditNoteDialog();
                      },
                    ),
                    IconButton(
                       icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                       onPressed: () {
                         // Parent handles deletion usually
                       },
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 0.0,
              runSpacing: 0.0,
              children: widget.exercise.sets.map((set) {
                return _buildSetButton(set);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetButton(ExerciseSet set) {
    // We bind directly to the set object properties.
    final bool isDone = set.done;
    final String label = isDone 
        ? '✓${set.repsDone ?? ""}' 
        : '${set.index}';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () async {
        // Optimistic Update
        setState(() {
            set.done = !set.done;
            if (set.done) {
                set.repsDone ??= widget.exercise.targetReps;
            }
        });

        // Notify parent to save and rebuild
        widget.onSave();
      },
      onLongPress: () {
        _showEditSetDialog(set);
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0, right: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
             // Weight Label
             Text(
               set.weight != null && set.weight! > 0 
                  ? '${set.weight!.toStringAsFixed(set.weight!.truncateToDouble() == set.weight ? 0 : 1)} кг' 
                  : ' ', // Keep a space so layout doesn't jump
               style: TextStyle(
                 fontSize: 12, 
                 fontWeight: FontWeight.bold,
                 color: isDark ? Colors.white70 : Colors.black87,
               ),
             ),
             const SizedBox(height: 4), // small gap
             Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDone ? Colors.green : (isDark ? Colors.grey[800] : Colors.grey[200]),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isDone ? Colors.green : Colors.grey),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isDone ? Colors.white : (isDark ? Colors.white : Colors.black),
                  fontWeight: FontWeight.bold,
                  fontSize: isDone ? 12 : 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSetDialog(ExerciseSet set) {
    final repsController = TextEditingController(text: (set.repsDone ?? widget.exercise.targetReps).toString());
    final weightController = TextEditingController(text: (set.weight ?? 0).toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Подход ${set.index}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: repsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Повторения'),
                autofocus: true,
              ),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Вес (кг)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newReps = int.tryParse(repsController.text);
                final newWeight = double.tryParse(weightController.text);

                set.repsDone = newReps;
                set.weight = newWeight;
                set.done = true; 
                
                widget.onSave();
                
                if (mounted) setState(() {}); // Force rebuild
                
                Navigator.pop(context);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  void _showEditNoteDialog() {
    final noteController = TextEditingController(text: widget.exercise.note);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Комментарий к упражнению'),
          content: TextField(
            controller: noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Например: тяжело, увеличить вес...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                widget.exercise.note = noteController.text.trim();
                widget.onSave();
                setState(() {}); // Rebuild to show/hide note
                Navigator.pop(context);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }
}
