import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/math_display.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({Key? key}) : super(key: key);

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final _chapterController = TextEditingController();
  String _subject = 'Physics';
  String _format = 'MCQ Only';
  int _count = 5;
  bool _isLoading = false;
  String _output = '';

  final List<String> _subjects = ['Physics', 'Chemistry', 'Mathematics', 'Biology', 'English', 'Social Science'];
  final List<String> _formats = ['MCQ Only', 'Short Answer Type', 'Mixed Board Format', 'Fill in the blanks'];

  void _generateTest() async {
    final chapter = _chapterController.text.trim();
    if (chapter.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a chapter name!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _output = '';
    });

    final testContent = await AIService.generateTest(_subject, chapter, _format, _count);

    if (mounted) {
      setState(() {
        _output = testContent;
        _isLoading = false;
      });

      // Add XP
      await StorageService.addXp(20);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Exam Practice Sheet generated! +20 XP!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  void _saveTest() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final docId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final chapter = _chapterController.text.trim();
    final doc = {
      'id': docId,
      'userId': user.uid,
      'type': 'test',
      'title': 'Test: $_subject - $chapter ($_format)',
      'content': _output,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await StorageService.saveMaterialLocal(user.uid, doc);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Practice test saved to archive!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Practice Test', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Instantly build structured practice questions, exercises, and mock papers matching your exact board standards.',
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
                  DropdownButtonFormField<String>(
                    value: _subject,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: _subjects.map((sub) {
                      return DropdownMenuItem(value: sub, child: Text(sub));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _subject = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _chapterController,
                    decoration: const InputDecoration(
                      labelText: 'Chapter Name',
                      hintText: 'e.g. Electric Charges and Fields',
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Question format
                  DropdownButtonFormField<String>(
                    value: _format,
                    decoration: const InputDecoration(labelText: 'Question Format'),
                    items: _formats.map((f) {
                      return DropdownMenuItem(value: f, child: Text(f));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _format = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Questions count
                  DropdownButtonFormField<int>(
                    value: _count,
                    decoration: const InputDecoration(labelText: 'Number of Questions'),
                    items: [5, 10, 15, 20].map((c) {
                      return DropdownMenuItem(value: c, child: Text('$c Questions'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _count = val);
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
                      onPressed: _generateTest,
                      child: const Text('Generate Practice Test', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const Text('Practice Paper & Key', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    icon: const Icon(Icons.bookmark_add, color: Colors.amber),
                    label: const Text('Save test', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    onPressed: _saveTest,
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
