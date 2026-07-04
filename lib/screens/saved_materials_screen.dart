import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/math_display.dart';

class SavedMaterialsScreen extends StatefulWidget {
  const SavedMaterialsScreen({Key? key}) : super(key: key);

  @override
  State<SavedMaterialsScreen> createState() => _SavedMaterialsScreenState();
}

class _SavedMaterialsScreenState extends State<SavedMaterialsScreen> {
  List<Map<String, dynamic>> _materials = [];
  String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  void _loadMaterials() {
    final user = AuthService.currentUser;
    if (user != null) {
      setState(() {
        _materials = StorageService.getSavedMaterials(user.uid);
      });
    }
  }

  void _deleteMaterial(String docId) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    await StorageService.deleteMaterialLocal(user.uid, docId);
    _loadMaterials();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document deleted from archive.')),
      );
    }
  }

  void _viewMaterial(Map<String, dynamic> doc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[600],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          doc['type'].toString().toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      Text(
                        doc['createdAt'] != null
                            ? DateTime.parse(doc['createdAt']).toString().substring(0, 16)
                            : '',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    doc['title'] ?? 'Study Material',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 24),
                  MathDisplay(text: doc['content'] ?? ''),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterType == 'all'
        ? _materials
        : _materials.where((m) => m['type'] == _filterType).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Materials Archive', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Filter Row Chips
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'All Documents'),
                  const SizedBox(width: 8),
                  _buildFilterChip('note', 'Study Notes'),
                  const SizedBox(width: 8),
                  _buildFilterChip('revision', 'Revision Sheets'),
                  const SizedBox(width: 8),
                  _buildFilterChip('timetable', 'Timetables'),
                  const SizedBox(width: 8),
                  _buildFilterChip('test', 'Practice Tests'),
                ],
              ),
            ),
          ),

          // Archive List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.archive_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'No saved documents found under this filter.',
                          style: TextStyle(color: Colors.grey[500], fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final type = item['type'] ?? 'note';
                      IconData icon = Icons.description;
                      Color color = Colors.blue;

                      if (type == 'revision') {
                        icon = Icons.flash_on;
                        color = Colors.amber;
                      } else if (type == 'timetable') {
                        icon = Icons.calendar_today;
                        color = Colors.green;
                      } else if (type == 'test') {
                        icon = Icons.quiz;
                        color = Colors.pink;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: color, size: 20),
                          ),
                          title: Text(
                            item['title'] ?? 'Untitled Document',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Saved on ${item['createdAt']?.toString().substring(0, 10) ?? ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => _deleteMaterial(item['id']),
                          ),
                          onTap: () => _viewMaterial(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String type, String label) {
    final isSelected = _filterType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() => _filterType = type);
        }
      },
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? Theme.of(context).colorScheme.primary : null,
      ),
    );
  }
}
