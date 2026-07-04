import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class MathDisplay extends StatelessWidget {
  final String text;

  const MathDisplay({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MarkdownBody(
      data: text,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          color: theme.textTheme.bodyLarge?.color,
          fontSize: 16,
          height: 1.5,
        ),
        h1: TextStyle(
          color: theme.colorScheme.primary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          height: 1.6,
        ),
        h2: TextStyle(
          color: theme.colorScheme.secondary,
          fontSize: 19,
          fontWeight: FontWeight.bold,
          height: 1.5,
        ),
        h3: TextStyle(
          color: theme.textTheme.titleLarge?.color,
          fontSize: 17,
          fontWeight: FontWeight.bold,
          height: 1.4,
        ),
        code: TextStyle(
          fontFamily: 'monospace',
          backgroundColor: isDark ? Colors.grey[850] : Colors.grey[200],
          color: isDark ? Colors.orange[300] : Colors.orange[800],
          fontSize: 14,
        ),
        codeblockPadding: const EdgeInsets.all(12),
        codeblockDecoration: BoxDecoration(
          color: isDark ? Colors.black38 : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? Colors.grey[850]! : Colors.grey[300]!,
          ),
        ),
        blockquote: TextStyle(
          color: isDark ? Colors.grey[300] : Colors.grey[700],
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[100],
          border: Border(
            left: BorderSide(
              color: theme.colorScheme.primary,
              width: 4,
            ),
          ),
        ),
      ),
    );
  }
}
