import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static final String _backendUrl = 'http://localhost:3001';

  // Cleans/rewrites math notation into clean LaTeX markdown for the markdown renderer
  static String fixMathFormatting(String text) {
    if (text.isEmpty) return text;

    // Replace display math delimiters \[ ... \] with $$ ... $$
    String result = text.replaceAllMapped(
      RegExp(r'\\\[(.*?)\\\]', dotAll: true),
      (match) => '\n\$\$\n${match.group(1)?.trim()}\n\$\$\n',
    );

    // Replace inline math delimiters \( ... \) with $ ... $
    result = result.replaceAllMapped(
      RegExp(r'\\\((.*?)\\\)', dotAll: true),
      (match) => '\$${match.group(1)?.trim()}\$',
    );

    // Replace typical raw unicode Greek / Math signs with LaTeX equivalents if they are outside math blocks
    // for standard clean presentation. But keeping it simple for markdown.
    return result;
  }

  // Common request dispatcher
  static Future<String> generate(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/api/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'prompt': prompt,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return fixMathFormatting(data['text'] ?? '');
        }
      } else if (response.statusCode == 429) {
        final data = jsonDecode(response.body);
        return 'Rate Limit: ${data['error'] ?? 'Please wait a moment.'}';
      }
      
      final errorData = jsonDecode(response.body);
      return 'Error: ${errorData['error'] ?? 'Server returned status code ${response.statusCode}'}';
    } catch (e) {
      return 'Error connecting to TaniOS AI backend: $e. Make sure your local backend server is running on http://localhost:3001.';
    }
  }

  // Prompt builders for different features
  static Future<String> solveDoubt(String question, String subject, String selectedClass) async {
    final prompt = '''
You are an elite, friendly AI Doubt Solver for students. Solve the following query:
Subject: $subject
Grade/Class: $selectedClass
Student Query: "$question"

Explain step-by-step with simple, clear layout, using clean formatting and appropriate formulas.
''';
    return await generate(prompt);
  }

  static Future<String> generateNotes(String subject, String chapter, String tone) async {
    final prompt = '''
You are an expert educator. Generate comprehensive, high-quality, structured study notes for:
Subject: $subject
Chapter: $chapter
Tone: $tone (e.g. detailed, simplified, visual)

Include key concepts, definitions, formulas, illustrative examples, and a summary. Format using Markdown.
''';
    return await generate(prompt);
  }

  static Future<String> generateRevisionSheet(String subject, String chapter) async {
    final prompt = '''
Create a high-impact, quick revision cheat-sheet for:
Subject: $subject
Chapter: $chapter

Summarize the entire chapter in 5 bullet-point sections, listing crucial formulas, key definitions, common mistakes to avoid, and 3 high-probability exam questions with short answers.
''';
    return await generate(prompt);
  }

  static Future<String> generateTimetable(String subject, int days, int hoursPerDay) async {
    final prompt = '''
Design a highly efficient study timetable/scheduler:
Subject/Exam: $subject
Duration: $days Days
Available Hours: $hoursPerDay Hours/Day

Create a day-by-day study roadmap, breaking down chapters, topics, revision slots, and break reminders. Give practical advice to maximize retention.
''';
    return await generate(prompt);
  }

  static Future<String> generateTest(String subject, String chapter, String examType, int questionsCount) async {
    final prompt = '''
Generate an interactive practice test/exam sheet:
Subject: $subject
Chapter: $chapter
Exam Format: $examType (e.g., MCQ, Short Answer, Mixed)
Number of Questions: $questionsCount

Create the questions clearly. Do not provide answers at the very top. Instead, place a distinct "ANSWER KEY" section at the very end of the output so the student can evaluate their performance.
''';
    return await generate(prompt);
  }
}
