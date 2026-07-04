import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/math_display.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({Key? key}) : super(key: key);

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  final _examController = TextEditingController();
  int _days = 5;
  int _hours = 4;
  bool _isLoading = false;
  String _output = '';

  void _generateTimetable() async {
    final exam = _examController.text.trim();
    if (exam.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify the subject or exam target!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _output = '';
    });

    final schedule = await AIService.generateTimetable(exam, _days, _hours);

    if (mounted) {
      setState(() {
        _output = schedule;
        _isLoading = false;
      });

      // Add XP
      await StorageService.addXp(20);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Timetable Roadmap generated! +20 XP!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  void _saveTimetable() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final docId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final exam = _examController.text.trim();
    final doc = {
      'id': docId,
      'userId': user.uid,
      'type': 'timetable',
      'title': 'Timetable: $exam ($_days Days)',
      'content': _output,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await StorageService.saveMaterialLocal(user.uid, doc);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Timetable successfully saved to archive!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable Planner', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get a day-by-day customized revision map and daily hours layout tailored specifically to hit your target grades.',
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Card inputs
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _examController,
                    decoration: const InputDecoration(
                      labelText: 'Syllabus / Board Exam Target',
                      hintText: 'e.g. CBSE Class 10 Physics Board Exam',
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Days selection dropdown
                  DropdownButtonFormField<int>(
                    value: _days,
                    decoration: const InputDecoration(labelText: 'Days Left for Preparation'),
                    items: [3, 5, 7, 10, 15, 30].map((d) {
                      return DropdownMenuItem(value: d, child: Text('$d Days'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _days = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Study hours per day
                  DropdownButtonFormField<int>(
                    value: _hours,
                    decoration: const InputDecoration(labelText: 'Available Study Hours / Day'),
                    items: [2, 3, 4, 6, 8, 10].map((h) {
                      return DropdownMenuItem(value: h, child: Text('$h Hours/Day'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _hours = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  if (_isLoading)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _generateTimetable,
                      child: const Text('Build My Timetable', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Outputs display
            if (_output.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Day-by-Day Roadmap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    icon: const Icon(Icons.bookmark_add, color: Colors.amber),
                    label: const Text('Save planner', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    onPressed: _saveTimetable,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: MathDisplay(text: _output),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
