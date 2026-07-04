import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/math_display.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({Key? key}) : super(key: key);

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _chapterController = TextEditingController();
  String _subject = 'Physics';
  String _tone = 'Detailed Summary';
  bool _isLoading = false;
  String _output = '';

  final List<String> _subjects = ['Physics', 'Chemistry', 'Mathematics', 'Biology', 'English', 'Social Science'];
  final List<String> _tones = ['Detailed Summary', 'Simplified explanations', 'Concept Maps layout', 'Quick Q&A focus'];

  void _generateNotes() async {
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

    final notes = await AIService.generateNotes(_subject, chapter, _tone);

    if (mounted) {
      setState(() {
        _output = notes;
        _isLoading = false;
      });

      // Add XP
      await StorageService.addXp(20);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Study Notes generated! +20 XP!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  void _saveNotes() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final docId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final chapter = _chapterController.text.trim();
    final doc = {
      'id': docId,
      'userId': user.uid,
      'type': 'note',
      'title': '$_subject: $chapter ($_tone)',
      'content': _output,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await StorageService.saveMaterialLocal(user.uid, doc);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notes successfully saved to archive!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Study Notes', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header description
            Text(
              'Instantly generate comprehensive, beautifully structured study notes and summaries for any syllabus chapter.',
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Form Fields Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  // Subject Selector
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

                  // Chapter Input
                  TextField(
                    controller: _chapterController,
                    decoration: const InputDecoration(
                      labelText: 'Chapter / Concept Name',
                      hintText: 'e.g. Newton\'s Laws of Motion',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Explanatory Tone
                  DropdownButtonFormField<String>(
                    value: _tone,
                    decoration: const InputDecoration(labelText: 'Notes Focus/Tone'),
                    items: _tones.map((t) {
                      return DropdownMenuItem(value: t, child: Text(t));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _tone = val);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Generate Button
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
                      onPressed: _generateNotes,
                      child: const Text('Generate Study Notes', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const Text('Generated Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    icon: const Icon(Icons.bookmark_add, color: Colors.amber),
                    label: const Text('Save notes', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    onPressed: _saveNotes,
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
