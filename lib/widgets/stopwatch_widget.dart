import 'dart:async';
import 'package:flutter/material.dart';

class StopwatchWidget extends StatefulWidget {
  const StopwatchWidget({super.key});

  @override
  State<StopwatchWidget> createState() => _StopwatchWidgetState();
}

class _StopwatchWidgetState extends State<StopwatchWidget> {
  late Stopwatch _stopwatch;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_stopwatch.isRunning) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
    } else {
      _stopwatch.start();
    }
    setState(() {});
  }

  void _resetTimer() {
    _stopwatch.reset();
    setState(() {});
  }

  String _formatTime(int milliseconds) {
    int hundreds = (milliseconds / 10).truncate();
    int seconds = (hundreds / 100).truncate();
    int minutes = (seconds / 60).truncate();

    String minutesStr = (minutes % 60).toString().padLeft(2, '0');
    String secondsStr = (seconds % 60).toString().padLeft(2, '0');
    
    // Only show hours if > 0, otherwise show mm:ss
    if (minutes >= 60) {
       int hours = (minutes / 60).truncate();
       String hoursStr = hours.toString().padLeft(2, '0');
       return "$hoursStr:$minutesStr:$secondsStr";
    }
    return "$minutesStr:$secondsStr";
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _toggleTimer,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                    color: _stopwatch.isRunning ? Colors.red : Colors.green,
                    size: 32,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(_stopwatch.elapsedMilliseconds),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            if (_stopwatch.elapsedMilliseconds > 0) ...[
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _resetTimer,
                child: const Icon(Icons.refresh, color: Colors.grey, size: 32),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
