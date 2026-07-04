import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/revision_screen.dart';
import 'screens/timetable_screen.dart';
import 'screens/test_screen.dart';
import 'screens/subscribe_screen.dart';
import 'screens/saved_materials_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await AuthService.loadSavedUser();

  runApp(const TaniOSApp());
}

class TaniOSApp extends StatelessWidget {
  const TaniOSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = StorageService.isDarkMode;

    return MaterialApp(
      title: 'TaniOS AI',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      
      // Premium Light Theme
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF4F46E5), // Indigo Accent
          secondary: Color(0xFF06B6D4), // Cyan Accent
          surface: Colors.white,
          error: Colors.redAccent,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      // Premium Dark Theme (Deep Navy/Black)
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1), // Royal Indigo
          secondary: Color(0xFF22D3EE), // Vivid Cyan
          surface: Color(0xFF131926), // Premium Card navy
          error: Colors.redAccent,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0E17), // Solid premium dark background
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0E17),
          foregroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1D263B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      
      initialRoute: AuthService.isLoggedIn ? '/dashboard' : '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/chat': (context) => const ChatScreen(),
        '/notes': (context) => const NotesScreen(),
        '/revision': (context) => const RevisionScreen(),
        '/timetable': (context) => const TimetableScreen(),
        '/test': (context) => const TestScreen(),
        '/subscribe': (context) => const SubscribeScreen(),
        '/saved_materials': (context) => const SavedMaterialsScreen(),
      },
    );
  }
}
