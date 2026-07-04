import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedClass = StorageService.selectedClass;
  String _selectedBoard = StorageService.selectedBoard;
  int _xp = StorageService.xp;
  int _streak = StorageService.streak;

  final List<String> _classes = ['Class 8', 'Class 9', 'Class 10', 'Class 11'];
  final List<String> _boards = ['CBSE', 'RBSE', 'ICSE', 'State Board'];

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String route,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Navigator.of(context).pushReplacementNamed(route);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.star, color: Colors.amber),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/subscribe');
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Welcome & Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(color: Colors.grey[500], fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.displayName ?? 'Student',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                // Board and Class Chip controls
                Row(
                  children: [
                    DropdownButton<String>(
                      value: _selectedBoard,
                      dropdownColor: theme.colorScheme.surface,
                      underline: Container(),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                      items: _boards.map((b) {
                        return DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (val) async {
                        if (val != null) {
                          setState(() => _selectedBoard = val);
                          await StorageService.setSelectedBoard(val);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _selectedClass,
                      dropdownColor: theme.colorScheme.surface,
                      underline: Container(),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                      items: _classes.map((c) {
                        return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (val) async {
                        if (val != null) {
                          setState(() => _selectedClass = val);
                          await StorageService.setSelectedClass(val);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Streak & XP Metrics Display
            Row(
              children: [
                _buildStatCard(Icons.local_fire_department, 'Daily Streak', '$_streak Days', Colors.orange, ),
                const SizedBox(width: 12),
                _buildStatCard(Icons.stars, 'Total Experience', '$_xp XP', Colors.indigoAccent),
              ],
            ),
            const SizedBox(height: 24),

            // Active gamified mission card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withOpacity(0.9),
                    theme.colorScheme.secondary.withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, size: 36, color: Colors.amber),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DAILY MISSION ACTIVE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Solve 2 study doubts today!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Progress: 0 / 2 doubts completed (+50 XP bonus)',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Tools Title
            const Text(
              'Interactive AI Tools',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Grid of AI Tools
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.05,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildToolCard(
                  icon: Icons.chat,
                  title: 'Doubt Solver',
                  subtitle: 'Interactive AI Chat',
                  color: Colors.deepPurpleAccent,
                  route: '/chat',
                ),
                _buildToolCard(
                  icon: Icons.book,
                  title: 'Study Notes',
                  subtitle: 'Comprehensive summaries',
                  color: Colors.blueAccent,
                  route: '/notes',
                ),
                _buildToolCard(
                  icon: Icons.flash_on,
                  title: 'Revision Cards',
                  subtitle: 'Quick key insights',
                  color: Colors.amber,
                  route: '/revision',
                ),
                _buildToolCard(
                  icon: Icons.calendar_today,
                  title: 'Study Planner',
                  subtitle: 'Custom study calendar',
                  color: Colors.greenAccent,
                  route: '/timetable',
                ),
                _buildToolCard(
                  icon: Icons.quiz,
                  title: 'Test Generator',
                  subtitle: 'MCQ & short-answer prep',
                  color: Colors.pinkAccent,
                  route: '/test',
                ),
                _buildToolCard(
                  icon: Icons.archive,
                  title: 'Saved Archive',
                  subtitle: 'Your study guides repo',
                  color: Colors.tealAccent,
                  route: '/saved_materials',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
