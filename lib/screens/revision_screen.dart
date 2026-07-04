import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/math_display.dart';

class RevisionScreen extends StatefulWidget {
  const RevisionScreen({Key? key}) : super(key: key);

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  final _chapterController = TextEditingController();
  String _subject = 'Physics';
  bool _isLoading = false;
  String _output = '';

  final List<String> _subjects = ['Physics', 'Chemistry', 'Mathematics', 'Biology', 'English', 'Social Science'];

  void _generateRevision() async {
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

    final sheet = await AIService.generateRevisionSheet(_subject, chapter);

    if (mounted) {
      setState(() {
        _output = sheet;
        _isLoading = false;
      });

      // Add XP
      await StorageService.addXp(20);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Smart Revision Sheet generated! +20 XP!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  void _saveRevision() async {
    final user = AuthService.currentUser;
    if (user == null) return;

    final docId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final chapter = _chapterController.text.trim();
    final doc = {
      'id': docId,
      'userId': user.uid,
      'type': 'revision',
      'title': 'Revision: $_subject - $chapter',
      'content': _output,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await StorageService.saveMaterialLocal(user.uid, doc);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revision saved successfully to archive!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Revision Sheet', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate highly targeted revision sheets listing key formulas, core concepts, and high-yield practice questions.',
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
                      hintText: 'e.g. Thermodynamics',
                    ),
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
                      onPressed: _generateRevision,
                      child: const Text('Generate Revision Sheet', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  const Text('Key Cheat-sheet & Qs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    icon: const Icon(Icons.bookmark_add, color: Colors.amber),
                    label: const Text('Save cheat-sheet', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    onPressed: _saveRevision,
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
